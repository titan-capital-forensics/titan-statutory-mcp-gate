# SPDX-FileCopyrightText: 2026 TITAN Capital Forensics LLC
#
# SPDX-License-Identifier: Apache-2.0
#
# RFC 166 (pkgs/by-name) compatible Nixpkgs derivation for titan-statutory-mcp-gate.
{
  lib,
  buildPythonPackage,
  setuptools,
  cryptography,
  pytestCheckHook,
  src ? ../..,
}:

buildPythonPackage rec {
  pname = "titan-statutory-mcp-gate";
  version = "1.0.1";
  pyproject = true;

  inherit src;

  build-system = [ setuptools ];

  dependencies = [ cryptography ];

  nativeCheckInputs = [ pytestCheckHook ];

  pythonImportsCheck = [
    "titan_statutory_mcp_gate"
    "titan_statutory_mcp_gate.gate_engine"
    "titan_statutory_mcp_gate.cli"
  ];

  meta = {
    description = "Stateless diagnostic statutory applicability and Ed25519 workpaper hash MCP gate";
    homepage = "https://titancapitalforensics.com/";
    changelog = "https://github.com/titan-capital-forensics/titan-statutory-mcp-gate/blob/v${version}/CHANGELOG.md";
    license = lib.licenses.asl20;
    mainProgram = "titan-statutory-mcp-gate";
    platforms = lib.platforms.unix;
  };
}
