<!--
SPDX-FileCopyrightText: 2026 TITAN Capital Forensics LLC
SPDX-License-Identifier: Apache-2.0
-->

# Governance — `titan-statutory-mcp-gate`

## 1. Project Stewardship
`titan-statutory-mcp-gate` is an Apache-2.0 stateless Model Context Protocol (MCP) diagnostic server maintained by **TITAN Capital Forensics LLC**. Current active maintainer bus factor is **`1`** (`@shady-ismail-titan`).

## 2. Decision-Making & Change Control
- Routine fixes and documentation updates merge via Pull Request once all automated gates pass (`pytest -W error`, `ruff check`, `bandit -r src`, `CodeQL`, `FSFE REUSE 3.3`).
- Breaking JSON-RPC schema or MCP tool-contract changes require a public GitHub Issue RFC open for at least 7 calendar days prior to release and a SemVer major/minor version bump documented in [CHANGELOG.md](CHANGELOG.md).

## 3. Earned Maintainer Ladder (`bus_factor = 1 -> >= 2`)
1. **Contributor:** Submits DCO-signed PRs (`git commit -s`, per `https://developercertificate.org/`).
2. **Cryptographic Custodian:** Independent peer verifying release archives with `scripts/verify-release.sh` (zero write/org permissions). See [CUSTODIAN.md](CUSTODIAN.md).
3. **Co-Maintainer:** Awarded to an independent contributor (distinct organizational affiliation) who completes `>= 5` non-trivial merged PRs over `>= 90` calendar days with constructive public reviews.

## 4. Continuity & Succession
- **Unplanned Unavailability (`> 30 days`):** While `bus_factor = 1`, the codebase is Apache-2.0 licensed and archived on PyPI, CERN Zenodo, and UNESCO Software Heritage so users can fork seamlessly. Once `>= 2` maintainers exist, active maintainers assume release and security authority by majority vote.
- **Automated Bot Exemption:** `dependabot[bot]` and `renovate[bot]` commits are exempt from human DCO `Signed-off-by` trailers.

## 5. Security & Disclosure
Report vulnerabilities privately per [SECURITY.md](SECURITY.md). Security advisories are published in OASIS CSAF 2.0 and OpenVEX v0.2.0 formats.

> **OpenSSF Best Practices Disclosure:** Current badge level is **Passing** (`#17188`, `bus_factor = 1`). This project does **not** claim OpenSSF Silver or Gold certification until all Silver criteria—including `>= 2` independent maintainers—are formally verified.
