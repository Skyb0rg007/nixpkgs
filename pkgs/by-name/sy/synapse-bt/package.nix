{
  lib,
  fetchFromGitHub,
  rustCrates,
  rustPlatform,
  pkg-config,
  openssl,
}:

rustPlatform.buildRustPackage {
  pname = "synapse-bt";
  version = "1.0-unstable-2023-02-06";

  src = fetchFromGitHub {
    owner = "Luminarys";
    repo = "synapse";
    rev = "2165fe22589d7255e497d196c1d42b4c2ace1408";
    hash = "sha256-2irXNgEK9BjRuNu3DUMElmf2vIpGzwoFneAEe97GRh4=";
  };

  cargoHash = "sha256-ebqUH01h4B3Aq3apSKpae8ncaFirbrZiDxjiQM9kzg4=";

  allowOutdatedCrates = [
    "ring@0.16"
    "rustls@0.18"
    "rustls@0.19"
    "webpki-roots@0.20"
    "webpki-roots@0.21"
  ];

  nativeBuildInputs = [
    rustCrates.checkHook
    pkg-config
  ];
  buildInputs = [ openssl ];

  cargoBuildFlags = [ "--all" ];

  meta = {
    description = "Flexible and fast BitTorrent daemon";
    homepage = "https://synapse-bt.org/";
    license = lib.licenses.isc;
    maintainers = with lib.maintainers; [ dywedir ];
  };
}
