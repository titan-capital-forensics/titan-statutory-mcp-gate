# SPDX-FileCopyrightText: 2026 TITAN Capital Forensics LLC
#
# SPDX-License-Identifier: Apache-2.0

class TitanStatutoryMcpGate < Formula
  include Language::Python::Virtualenv

  desc "Stateless statutory applicability and Ed25519 workpaper hash MCP gate"
  homepage "https://titancapitalforensics.com/"
  url "https://files.pythonhosted.org/packages/47/c0/e524ddeffb77d68b0503dabdc2a2663dc829de0ff58b1a09415e5a865d30/titan_statutory_mcp_gate-1.0.1.tar.gz"
  sha256 "3a60d5c2b09a200e517a431e17db64cf23bf4b4cdf0c65bb1ab2ea6a4926c02b"
  license "Apache-2.0"

  depends_on "python@3.12"

  def install
    venv = virtualenv_create(libexec, "python3.12")
    venv.pip_install_and_link buildpath
  end

  test do
    output = shell_output("#{bin}/titan-statutory-mcp-gate --schema-tokens")
    refute_empty output
  end
end
