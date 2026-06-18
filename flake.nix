{
  description = "EnergyPlus and BCVTB packages for Nix flakes";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-24.05";
    flake-parts.url = "github:hercules-ci/flake-parts";
    flake-parts.inputs.nixpkgs-lib.follows = "nixpkgs";
  };

  outputs =
    inputs@{ flake-parts, nixpkgs, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [ "x86_64-linux" ];

      perSystem =
        { system, ... }:
        let
          pkgs = import nixpkgs {
            inherit system;
            config.permittedInsecurePackages = [
              "openssl-1.1.1w"
            ];
          };

          energyplus = pkgs.callPackage ./packages/energyplus/package.nix { };
          bcvtb = pkgs.callPackage ./packages/bcvtb/package.nix { };
        in
        {
          packages = {
            inherit energyplus bcvtb;
            default = energyplus;
          };

          checks = {
            energyplus-smoke = pkgs.runCommand "energyplus-smoke" { } ''
              set -eu

              test -d "${energyplus}"
              test -x "${energyplus}/bin/energyplus"
              for exe in energyplus energyplus-9.5.0 ExpandObjects EPMacro ReadVarsESO; do
                test -e "${energyplus}/bin/$exe"
              done

              "${energyplus}/bin/energyplus" --version > energyplus-version.txt

              mkdir -p "$out"
              cp energyplus-version.txt "$out/"
            '';

            bcvtb-smoke = pkgs.runCommand "bcvtb-smoke" { } ''
              set -euo pipefail

              test -d "${bcvtb}"
              test -n "$(find "${bcvtb}" -mindepth 1 -print -quit)"
              test -d "${bcvtb}/bin"
              test -n "$(find "${bcvtb}/bin" -type f -print -quit)"

              while IFS= read -r file; do
                if [ ! -x "$file" ]; then
                  echo "Expected executable file: $file" >&2
                  exit 1
                fi
              done < <(find "${bcvtb}/bin" -type f)

              if [ -x "${bcvtb}/bin/bcvtb" ]; then
                set +e
                timeout 20s "${bcvtb}/bin/bcvtb" -help > bcvtb-help.txt 2>&1
                status=$?
                set -e

                if grep -E "bad interpreter|No such file|not found|Permission denied|cannot execute" bcvtb-help.txt; then
                  cat bcvtb-help.txt >&2
                  exit 1
                fi

                if [ "$status" -eq 126 ] || [ "$status" -eq 127 ]; then
                  cat bcvtb-help.txt >&2
                  exit "$status"
                fi
              fi

              mkdir -p "$out"
              if [ -f bcvtb-help.txt ]; then
                cp bcvtb-help.txt "$out/"
              fi
            '';
          };
        };
    };
}
