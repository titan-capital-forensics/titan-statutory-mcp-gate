<!--
SPDX-FileCopyrightText: 2026 TITAN Capital Forensics LLC
SPDX-License-Identifier: Apache-2.0
-->

# Architecture, Security Assurance Case & Roadmap — `titan-statutory-mcp-gate`

## 1. Architecture Overview
`titan-statutory-mcp-gate` is a minimal, stateless Python package implementing a JSON-RPC 2.0 Model Context Protocol (MCP) diagnostic server over stdio:

- `src/titan_statutory_mcp_gate/gate_engine.py`: Pure, deterministic evaluation functions (`_eval_cbp_drawback`, `_eval_eu_cbam_eudr`, `_eval_irs_179d_cmmc`, `_eval_uae_qfzp_gdpr`), strict numeric/type input validators (`_as_finite_float`, `_as_bool`, `_as_str`, `GateInputError`), offline Ed25519 workpaper signature verification (`_verify_ed25519_workpaper`), and JSON-RPC dispatch (`call_tool`, `handle_jsonrpc_message`).
- `src/titan_statutory_mcp_gate/cli.py`: Minimal stdio loop reading newline-delimited JSON-RPC frames with strict error isolation.
- `tests/test_gate_engine.py` & `.clusterfuzzlite/fuzz_gate.py`: Unit tests and Atheris fuzzing harness covering malformed inputs, NaN/Inf rejection, and protocol framing edge cases.

## 2. Security Design & Threat Model (Assurance Case)
| Security Property | Enforcement Mechanism | Verification Evidence |
| :--- | :--- | :--- |
| Zero persistent state / zero PII storage | Pure in-memory evaluation; no database, disk writes, or telemetry beacons | `src/titan_statutory_mcp_gate/gate_engine.py` |
| Strict input validation | Rejects `NaN`, `Infinity`, oversized/wrong-type fields via `GateInputError` | `pytest -v -W error`, ClusterFuzzLite (`fuzz_gate.py`) |
| Minimal dependency attack surface | Zero runtime third-party network clients; hash-pinned CI deps (`--require-hashes`) | `.github/requirements-ci.txt`, `pyproject.toml` |
| Static & dynamic security testing | Automated `Ruff`, `Bandit`, `CodeQL`, `ClusterFuzzLite`, `OpenSSF Scorecard` | `.github/workflows/{ci,codeql,cflite_batch,scorecard}.yml` |
| Cryptographic release integrity | Keyless Sigstore Cosign bundles + SLSA Build L3 `.intoto.jsonl` + `scripts/verify-release.sh` | `.github/workflows/sign-release.yml` |
| License & SBOM hygiene | `FSFE REUSE 3.3` CI enforcement on every commit (`Apache-2.0`) | `REUSE.toml`, `.github/workflows/ci.yml` |

## 3. Coding Standards & Mandatory Testing Policy
- **Python Style & Lint:** `ruff check src tests` must exit `0` with zero warnings.
- **Security Lint:** `bandit -r src` must report zero unresolved findings.
- **Test Policy:** All bug fixes and feature PRs must include automated regression tests passing under `pytest -v -W error` across Python `3.10`–`3.13`.

## 4. Roadmap
- **v1.0.x (Current):** Stateless statutory diagnostic gate, PyPI PEP 740 attestations, SLSA L3 provenance, OpenSSF Best Practices Passing (`#17188`).
- **v1.1.x (Next):** Onboard first independent Cryptographic Custodian (`CUSTODIAN.md`), expand boundary-case unit tests via `good-first-issue`, add optional JSON Schema validation fixtures.
- **v1.2+ (Multi-Maintainer Milestone):** Transition to `>= 2` independent maintainers (`bus_factor >= 2`) and complete remaining OpenSSF Best Practices Silver & Gold human-governance criteria.
