# energy-nix

Nix flake packages for EnergyPlus and BCVTB.

## Usage

Add this repository as a flake input and reference the packages from your system:

```nix
{
  inputs.energy-nix.url = "github:pablito2020/energy-nix";

  outputs =
    { energy-nix, nixpkgs, ... }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; };
    in
    {
      devShells.${system}.default = pkgs.mkShell {
        packages = [
          energy-nix.packages.${system}.energyplus
          energy-nix.packages.${system}.bcvtb
        ];
      };
    };
}
```

For tools that scan EnergyPlus application directories, use:

```nix
energy-nix.packages.${system}.energyplus.passthru.appsDir
```

That path contains an `EnergyPlus-version` symlink to the packaged EnergyPlus installation.
