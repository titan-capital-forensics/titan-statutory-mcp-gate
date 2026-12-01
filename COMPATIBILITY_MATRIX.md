<!-- SPDX-FileCopyrightText: 2026 TITAN Capital Forensics LLC -->
<!-- SPDX-License-Identifier: Apache-2.0 -->

# Packaging & Platform Compatibility Matrix (`titan-statutory-mcp-gate` v1.0.1)

| Target / Distribution | Artifact Path | Build & Verification Method | CI Verified | Status |
| :--- | :--- | :--- | :---: | :--- |
| **PyPI (Python 3.10 – 3.13)** | `pyproject.toml` (`titan-statutory-mcp-gate==1.0.1`) | `pytest -v -W error` | Yes | Live on PyPI |
| **Nix / Nixpkgs (RFC 166)** | `flake.nix`, `flake.lock`, `packaging/nixpkgs/package.nix` | `nix build` + `nix flake check --no-update-lock-file` (`nixos-25.05`, `cryptography` linked from nixpkgs) | Yes | Verified in CI |
| **Debian 13 (Trixie)** | `packaging/debian/` | `dpkg-buildpackage -us -uc -b` + `lintian --fail-on error` + `apt-get install` + CLI test | Yes | Verified in CI |
| **Fedora 42 (RPM)** | `packaging/fedora/python-titan-statutory-mcp-gate.spec` | `rpmbuild -ba` + `rpmlint` (0 errors) + `dnf install` + `%check` + CLI test | Yes | Verified in CI |
| **Homebrew (Formula)** | `packaging/homebrew/titan-statutory-mcp-gate.rb` | Pinned PyPI `1.0.1` sdist SHA-256 + `ruby -c` syntax gate | Syntax & SHA | Tap-Ready |
| **GNU Guix** | `packaging/guix/guix.scm` | Balanced S-expression & `propagated-inputs (python-cryptography)` lint | Syntax Only | Experimental |
| **ClusterFuzzLite (Atheris)** | `.clusterfuzzlite/` | `google/clusterfuzzlite` batch fuzzing with hash-pinned `cryptography` + seed corpus | Yes | Active |
| **Google OSS-Fuzz** | `packaging/oss-fuzz/` | Upstream-ready pack gated behind objective downstream criticality threshold | Readiness Pack | Gated (Not Submitted) |
