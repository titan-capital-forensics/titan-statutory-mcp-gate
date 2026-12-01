<!-- SPDX-FileCopyrightText: 2026 TITAN Capital Forensics LLC -->
<!-- SPDX-License-Identifier: Apache-2.0 -->

# Google OSS-Fuzz Readiness Pack (`titan-statutory-mcp-gate`)

Upstream-ready Google OSS-Fuzz configuration (`project.yaml`, `Dockerfile`, `build.sh`) synchronized with `.clusterfuzzlite/`.

## Honest Status & Objective Criticality Gate

**Current status:** **NOT YET SUBMITTED** to `google/oss-fuzz` (gated behind objective downstream adoption).

- [x] JSON-RPC MCP message handler Atheris harness with hash-pinned `cryptography` and seed corpus
- [x] Green ClusterFuzzLite CI (`cflite_batch.yml`)
- [x] Live PyPI distribution (`titan-statutory-mcp-gate==1.0.1`)
- [ ] Sustained 30-day green weekly ClusterFuzzLite streak
- [ ] Upstream distro distribution (Nixpkgs / Debian / Fedora / Homebrew) and >= 5 independent downstream dependents
