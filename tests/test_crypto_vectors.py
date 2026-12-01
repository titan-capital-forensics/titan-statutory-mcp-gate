# SPDX-FileCopyrightText: 2026 TITAN Capital Forensics LLC
#
# SPDX-License-Identifier: Apache-2.0
"""Offline RFC 8032, NIST FIPS 180-4 (ACVP-format), and Wycheproof-class crypto vector tests."""

from __future__ import annotations

import base64
import hashlib
import json
import unittest
from pathlib import Path

from cryptography.exceptions import InvalidSignature
from cryptography.hazmat.primitives.asymmetric import ed25519

from titan_statutory_mcp_gate.gate_engine import GateInputError, call_tool

VECTORS_PATH = Path(__file__).resolve().parent / "vectors" / "rfc8032_sha256_vectors.json"
ED25519_GROUP_ORDER_L = 2**252 + 27742317777372353535851937790883648493
SPKI_ED25519_PREFIX = bytes.fromhex("302a300506032b6570032100")


class TestCryptoVectorsOffline(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        cls.vectors = json.loads(VECTORS_PATH.read_text(encoding="utf-8"))

    def test_fips180_4_sha256_vectors_exact(self) -> None:
        for vec in self.vectors["sha256_fips180_4_vectors"]:
            with self.subTest(vector=vec["id"]):
                got = hashlib.sha256(vec["msg_utf8"].encode("utf-8")).hexdigest()
                self.assertEqual(got, vec["expected_sha256"])

    def test_rfc8032_section_7_1_positive_and_malleability_negative(self) -> None:
        for vec in self.vectors["ed25519_rfc8032_section_7_1"]:
            with self.subTest(vector=vec["id"]):
                seed = bytes.fromhex(vec["seed_hex"])
                pub = bytes.fromhex(vec["pub_hex"])
                msg = bytes.fromhex(vec["msg_hex"])
                sig = bytes.fromhex(vec["sig_hex"])

                sk = ed25519.Ed25519PrivateKey.from_private_bytes(seed)
                pk = ed25519.Ed25519PublicKey.from_public_bytes(pub)
                self.assertEqual(sk.public_key().public_bytes_raw(), pub)
                self.assertEqual(sk.sign(msg), sig)
                pk.verify(sig, msg)

                # Wycheproof-class negative: non-canonical S + L scalar malleability MUST be rejected
                r_part, s_int = sig[:32], int.from_bytes(sig[32:], "little")
                malleated_s = s_int + ED25519_GROUP_ORDER_L
                self.assertLess(malleated_s, 2**256)
                malleated_sig = r_part + malleated_s.to_bytes(32, "little")
                with self.assertRaises(InvalidSignature):
                    pk.verify(malleated_sig, msg)

                # Single-bit flip in R and S MUST be rejected
                flipped_r = bytes([sig[0] ^ 0x01]) + sig[1:]
                flipped_s = sig[:-1] + bytes([sig[-1] ^ 0x01])
                with self.assertRaises(InvalidSignature):
                    pk.verify(flipped_r, msg)
                with self.assertRaises(InvalidSignature):
                    pk.verify(flipped_s, msg)

    def test_mcp_gate_end_to_end_verified_spki_and_fail_closed_tamper(self) -> None:
        vec0 = self.vectors["ed25519_rfc8032_section_7_1"][0]
        vec1 = self.vectors["ed25519_rfc8032_section_7_1"][1]
        sk0 = ed25519.Ed25519PrivateKey.from_private_bytes(bytes.fromhex(vec0["seed_hex"]))
        pub0_raw = bytes.fromhex(vec0["pub_hex"])
        pub0_b64 = base64.b64encode(pub0_raw).decode("ascii")
        pub0_spki_b64 = base64.b64encode(SPKI_ED25519_PREFIX + pub0_raw).decode("ascii")
        pub1_b64 = base64.b64encode(bytes.fromhex(vec1["pub_hex"])).decode("ascii")

        for sha_vec in self.vectors["sha256_fips180_4_vectors"]:
            payload = sha_vec["msg_utf8"]
            if not payload:
                continue
            digest = sha_vec["expected_sha256"]
            sig = sk0.sign(payload.encode("utf-8"))
            sig_b64 = base64.b64encode(sig).decode("ascii")

            with self.subTest(case=f"valid_raw:{sha_vec['id']}"):
                out = call_tool("verify_titan_ed25519_workpaper_hash", {
                    "workpaper_sha256": digest,
                    "canonical_payload": payload,
                    "signature_b64": sig_b64,
                    "authority_pub_b64": pub0_b64,
                })
                self.assertTrue(out["verified_cryptographically"])
                self.assertEqual(out["applicability_status"], "ED25519_SIGNATURE_VERIFIED")
                self.assertEqual(out["exposure_tier"], "LOW_AUTHENTIC_VERIFIED")

            with self.subTest(case=f"valid_spki:{sha_vec['id']}"):
                out_spki = call_tool("verify_titan_ed25519_workpaper_hash", {
                    "workpaper_sha256": digest,
                    "canonical_payload": payload,
                    "signature_b64": sig_b64,
                    "authority_pub_b64": pub0_spki_b64,
                })
                self.assertTrue(out_spki["verified_cryptographically"])

            with self.subTest(case=f"malleable_s_plus_l:{sha_vec['id']}"):
                r_part, s_int = sig[:32], int.from_bytes(sig[32:], "little")
                bad_sig_b64 = base64.b64encode(r_part + (s_int + ED25519_GROUP_ORDER_L).to_bytes(32, "little")).decode("ascii")
                out_bad = call_tool("verify_titan_ed25519_workpaper_hash", {
                    "workpaper_sha256": digest,
                    "canonical_payload": payload,
                    "signature_b64": bad_sig_b64,
                    "authority_pub_b64": pub0_b64,
                })
                self.assertFalse(out_bad["verified_cryptographically"])
                self.assertEqual(out_bad["applicability_status"], "ED25519_SIGNATURE_INVALID_TAMPER_DETECTED")

            with self.subTest(case=f"wrong_pubkey:{sha_vec['id']}"):
                out_wk = call_tool("verify_titan_ed25519_workpaper_hash", {
                    "workpaper_sha256": digest,
                    "canonical_payload": payload,
                    "signature_b64": sig_b64,
                    "authority_pub_b64": pub1_b64,
                })
                self.assertFalse(out_wk["verified_cryptographically"])
                self.assertEqual(out_wk["applicability_status"], "ED25519_SIGNATURE_INVALID_TAMPER_DETECTED")

            with self.subTest(case=f"sha256_tamper:{sha_vec['id']}"):
                tampered_sha = ("0" if digest[0] != "0" else "1") + digest[1:]
                out_tamp = call_tool("verify_titan_ed25519_workpaper_hash", {
                    "workpaper_sha256": tampered_sha,
                    "canonical_payload": payload,
                    "signature_b64": sig_b64,
                    "authority_pub_b64": pub0_b64,
                })
                self.assertFalse(out_tamp["verified_cryptographically"])
                self.assertEqual(out_tamp["applicability_status"], "SHA256_PAYLOAD_MISMATCH_TAMPER_DETECTED")

    def test_malformed_signature_length_fails_closed(self) -> None:
        vec0 = self.vectors["ed25519_rfc8032_section_7_1"][0]
        pub0_b64 = base64.b64encode(bytes.fromhex(vec0["pub_hex"])).decode("ascii")
        with self.assertRaises(GateInputError):
            call_tool("verify_titan_ed25519_workpaper_hash", {
                "workpaper_sha256": self.vectors["sha256_fips180_4_vectors"][1]["expected_sha256"],
                "signature_b64": base64.b64encode(b"short-sig").decode("ascii"),
                "authority_pub_b64": pub0_b64,
            })


if __name__ == "__main__":
    unittest.main()
