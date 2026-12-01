<!--
SPDX-FileCopyrightText: 2026 TITAN Capital Forensics LLC
SPDX-License-Identifier: Apache-2.0
-->

# Cryptographic Custodian Protocol — `titan-statutory-mcp-gate`

A **Cryptographic Custodian** independently verifies each tagged release (`vX.Y.Z`) without holding write or organization permissions (~15–30 min/release).

## Clean-Room Verification Command
```bash
git clone https://github.com/titan-capital-forensics/titan-statutory-mcp-gate.git
cd titan-statutory-mcp-gate
./scripts/verify-release.sh v1.0.1
```

To also produce a detached OpenPGP co-signature receipt with your personal key:
```bash
./scripts/verify-release.sh v1.0.1 --sign YOUR_GPG_KEY_ID
```

## What Is Verified
1. Git tag resolution (`refs/tags/<TAG>`) and tag signature status.
2. Exact SHA-256 parity between `<TAG>-source.tar.gz` and published `SHA256SUMS.txt`.
3. File-by-file SHA-256 manifest equality between `git archive` of `<TAG>` and the extracted release tarball (independent of gzip headers).
4. SLSA Build Level 3 `.intoto.jsonl` DSSE provenance subject digest match.
5. Sigstore Cosign `.sigstore.json` keyless signature verification against GitHub Actions OIDC identity (`sign-release.yml`).

## Submitting an Attestation
Attach `<TAG>-custodian-attestation.txt` and `<TAG>-custodian-attestation.txt.asc` to the GitHub Release discussion or via Pull Request.

## Offline & Strict Cryptographic Flags
- **Air-gapped verification:** Pre-download release artifacts into a directory and pass `--local-dir /path/to/assets` (disables all `curl` network access). Note: online `cosign` Rekor transparency verification requires network access unless verifying against an offline TUF root.
- **Strict enforcement:** Pass `--require-cosign` and/or `--require-slsa-verifier` (with `slsa-verifier` installed) to require full cryptographic SLSA Build L3 + Sigstore verification rather than DSSE payload subject inspection alone.
