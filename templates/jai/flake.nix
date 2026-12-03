{
  description = "Jai development environment (Jacket toolchain)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
    # Pin jacket's own nixpkgs: it builds jaic against LLVM 23 and a pinned Rust nightly,
    # which are not in every nixpkgs revision.
    jacket.url = "github:matteopolak/jacket";
  };

  outputs =
    {
      nixpkgs,
      flake-utils,
      jacket,
      ...
    }:
    flake-utils.lib.eachSystem
      [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ]
      (
        system:
        let
          pkgs = import nixpkgs { inherit system; };
          tools = jacket.packages.${system};
          # Upstream packages jaic (which installs jailsp and jailint) and jaifmt, but not
          # the `jacket` command itself. Add it to the same cargo invocation.
          jacketCli = tools.jaic.overrideAttrs (old: {
            pname = "jacket";
            cargoBuildFlags = old.cargoBuildFlags ++ [
              "-p"
              "jacket"
            ];
            meta = (old.meta or { }) // {
              description = "Command-line front end for the Jai toolchain";
              mainProgram = "jacket";
            };
          });
        in
        {
          packages = {
            default = jacketCli;
            jacket = jacketCli;
            inherit (tools) jaifmt;
          };

          devShells.default = pkgs.mkShell {
            packages = [
              jacketCli
              tools.jaifmt
              pkgs.just
            ];

            shellHook = ''
              echo "Jai dev shell: $(jaic --version)"
            '';
          };
        }
      );
}
