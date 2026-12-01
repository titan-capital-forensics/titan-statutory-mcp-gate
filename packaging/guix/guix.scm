;; SPDX-FileCopyrightText: 2026 TITAN Capital Forensics LLC
 ;;
 ;; SPDX-License-Identifier: Apache-2.0
 ;;
 ;; Experimental GNU Guix package definition for titan-statutory-mcp-gate.
 ;; Declares python-cryptography in propagated-inputs so native C/Rust bindings
 ;; resolve cleanly at runtime.

(use-modules (guix packages)
             (guix download)
             (guix build-system pyproject)
             (guix build-system python)
             ((guix licenses) #:prefix license:)
             (gnu packages check)
             (gnu packages python-build)
             (gnu packages python-crypto))

(define-public python-titan-statutory-mcp-gate
  (package
    (name "python-titan-statutory-mcp-gate")
    (version "1.0.1")
    (source
      (origin
        (method url-fetch)
        (uri (pypi-uri "titan_statutory_mcp_gate" version))
        (sha256
          (base32 "0ay04r4nmsmj3axna36z9i5vy8ygckdif7j3g98hw84sn31daq1s"))))
    (build-system pyproject-build-system)
    (native-inputs (list python-setuptools python-wheel python-pytest))
    (propagated-inputs (list python-cryptography))
    (home-page "https://titancapitalforensics.com/")
    (synopsis "Stateless diagnostic statutory applicability and Ed25519 MCP gate")
    (description
      "Stateless Model Context Protocol (MCP) diagnostic server providing US,
EU, and UAE statutory applicability screening, schema readiness validation, and
Ed25519 workpaper hash verification.")
    (license license:asl2.0)))

python-titan-statutory-mcp-gate
