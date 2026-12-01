# SPDX-FileCopyrightText: 2026 TITAN Capital Forensics LLC
#
# SPDX-License-Identifier: Apache-2.0
{
  description = "TITAN Statutory MCP Gate — Stateless diagnostic statutory applicability and Ed25519 workpaper hash gate";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/ac62194c3917d5f474c1a844b6fd6da2db95077d";
  };

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin" ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
    in
    {
      packages = forAllSystems (system:
        let
          pkgs = import nixpkgs { inherit system; };
          titan-statutory-mcp-gate = pkgs.python3Packages.callPackage ./packaging/nixpkgs/package.nix {
            src = self;
          };
        in
        {
          inherit titan-statutory-mcp-gate;
          default = titan-statutory-mcp-gate;
        });

      apps = forAllSystems (system: {
        default = {
          type = "app";
          program = "${self.packages.${system}.titan-statutory-mcp-gate}/bin/titan-statutory-mcp-gate";
        };
      });

      checks = forAllSystems (system:
        let
          pkgs = import nixpkgs { inherit system; };
          pkg = self.packages.${system}.titan-statutory-mcp-gate;
        in
        {
          package = pkg;
          cli-smoke = pkgs.runCommand "titan-statutory-mcp-gate-cli-smoke" {
            nativeBuildInputs = [ pkg ];
          } ''
            titan-statutory-mcp-gate --schema-tokens > "$out"
            titan-statutory-mcp-gate --help > /dev/null
            test -s "$out"
          '';
        });
    };
}
