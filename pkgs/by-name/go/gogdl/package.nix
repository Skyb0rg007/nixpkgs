{
  lib,
  python3Packages,
  fetchFromGitHub,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "gogdl";
  version = "1.4.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "Heroic-Games-Launcher";
    repo = "heroic-gogdl";
    tag = "v${finalAttrs.version}";
    fetchSubmodules = true;
    hash = "sha256-M3mKkjYzZDNboC3BsWC3Cw2TxnvxZ8n5Dbq/pgU8874=";
  };

  build-system = with python3Packages; [
    setuptools
  ];

  dependencies = with python3Packages; [
    requests
  ];

  pythonImportsCheck = [ "gogdl" ];

  meta = {
    description = "GOG Downloading module for Heroic Games Launcher";
    mainProgram = "gogdl";
    homepage = "https://github.com/Heroic-Games-Launcher/heroic-gogdl";
    license =
      with lib.licenses;
      AND [
        gpl3Only
        asl20 # xdelta3 in the gogdl_xdelta3 extension
      ];
    maintainers = [ ];
  };
})
