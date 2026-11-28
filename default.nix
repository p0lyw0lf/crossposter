{
  pkgs ? import <nixpkgs> { },
}:
let
  packages = import ./packages.nix { inherit pkgs; };
  containerArchs = [
    "gnu64"
    "aarch64-multiplatform"
  ];
  crossPackages = builtins.listToAttrs (
    map (
      arch:
      let
        pkgsCross = pkgs.pkgsCross.${arch};
        packages = import ./packages.nix { pkgs = pkgsCross; };
      in
      {
        name = arch;
        value = packages;
      }
    ) containerArchs
  );
in
{
  inherit packages crossPackages;
  devShells.default = import ./shell.nix { inherit pkgs; };
}
