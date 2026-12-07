{
  lib,
  buildPythonPackage,
  makeWrapper,

  # Build system
  hatchling,

  # Third-party dependencies
  aiofiles,
  boto3,
  mistletoe,
  pyarrow,
  pyjwt,
  sanic,
  sanic-ext,
  tzdata,

  # First-party dependencies
  crossposter-lib,

  # Runtime dependencies
  awscli2,
  bashNonInteractive,
  busybox,
  direnv,
  gitMinimal,
  gnused,
  gzip,
  nix,
}:
let
  fs = lib.fileset;
  sourceFiles = fs.unions [
    ./pyproject.toml
    (fs.fileFilter (file: file.hasExt "py" || file.hasExt "sh") ./src/rc)
    ./src/rc/templates
  ];
in
buildPythonPackage {
  pname = "rc";
  version = "0.1.1";
  pyproject = true;

  src = fs.toSource {
    root = ./.;
    fileset = sourceFiles;
  };

  build-system = [ hatchling ];

  dependencies = [
    aiofiles
    boto3
    crossposter-lib
    mistletoe
    pyarrow
    pyjwt
    sanic
    sanic-ext
    tzdata
  ];

  nativeBuildInputs = [
    makeWrapper
  ];

  buildInputs = [
    awscli2
    bashNonInteractive
    direnv
    gnused
    gzip
    nix
  ];

  postInstall = ''
    substituteInPlace $out/lib/python3*/site-packages/rc/sync_logs.py \
      --replace-fail "aws" "${awscli2}/bin/aws"


    wrapProgram $out/lib/python3*/site-packages/rc/build_draft.sh \
      --prefix PATH : ${
        lib.makeBinPath [
          busybox
          direnv
          gitMinimal
          nix
        ]
      }

    wrapProgram $out/lib/python3*/site-packages/rc/folder_to_tsv.sh \
      --prefix PATH : ${
        lib.makeBinPath [
          gzip
          gnused
        ]
      }
  '';
}
