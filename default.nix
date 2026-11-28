{
  pkgs ? import <nixpkgs> { },
  pkgsCross ? system: import <nixpkgs> { inherit system; },
}:
let
  packages = import ./packages.nix { inherit pkgs; };
  crossSystems = [
    "aarch64-linux"
    "x86_64-linux"
  ];
  crossPackages = builtins.listToAttrs (
    map (
      system:
      let
        packages = import ./packages.nix { pkgs = pkgsCross system; };
      in
      {
        name = system;
        value = packages;
      }
    ) crossSystems
  );
in
{
  inherit packages crossPackages;
  devShells.default = import ./shell.nix { inherit pkgs; };
}
