{
  pkgs ? import <nixpkgs> { },
}:

let
  pkgs' = pkgs.extend (
    final: prev: {
      python3 = prev.python3.override {
        packageOverrides = final: prev: {
          discordpy = prev.discordpy.override { withVoice = false; };

          bot-crossposter-lib = final.callPackage ./bot/package-lib.nix { };
          crossposter-lib = final.callPackage ./poster/package.nix { };
          rc-crossposter-lib = final.callPackage ./rc/package-lib.nix { };
        };
      };

      python3-bot-crossposter-env = final.python3.withPackages (ps: [ ps.bot-crossposter-lib ]);

      python3-rc-crossposter-env = final.python3.withPackages (ps: [ ps.rc-crossposter-lib ]);

      bot-crossposter = final.callPackage ./bot/package-bin.nix { };
      rc-crossposter-static = final.callPackage ./rc/web/package.nix { };

      rc-crossposter = final.callPackage ./rc/package-bin.nix { };
    }
  );

  export-packages = with pkgs'; [
    bot-crossposter
    rc-crossposter
  ];

  packages = builtins.listToAttrs (
    map (package: {
      name = package.pname;
      value = package;
    }) export-packages
  );

  containers = builtins.listToAttrs (
    map (
      package:
      let
        name = "${package.pname}";
      in
      {
        inherit name;
        value = pkgs'.dockerTools.buildImage {
          inherit name;
          copyToRoot = pkgs'.buildEnv {
            name = "image-root";
            pathsToLink = [ "/bin" ];
            paths = [ pkgs'.bash ];
          };
          config = {
            Cmd = [ "${package}/bin/${package.meta.mainProgram}" ];
            Env = [ "SSL_CERT_FILE=${pkgs'.cacert}/etc/ssl/certs/ca-bundle.crt" ];
          };
        };
      }
    ) export-packages
  );
in
packages // { inherit containers; }
