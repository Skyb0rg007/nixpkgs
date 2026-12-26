{
  lib,
  rustCrates,
  rustPlatform,
  fetchFromGitHub,
  nix-update-script,
  protobuf,
  pkg-config,
  openssl,
}:
let
  pname = "teller";
  version = "2.0.7";
  date = "2024-05-19";
in
rustPlatform.buildRustPackage {
  inherit pname version;

  src = fetchFromGitHub {
    owner = "tellerops";
    repo = "teller";
    rev = "v${version}";
    hash = "sha256-CI74nMMTIPwjJfy7ASR19V6EbYZ62NoAOxlP3Xt2BuI=";
  };

  cargoHash = "sha256-PSa4EEDEFdFpfYPG5M5wMwfq3WSqMw5d8a+mKgBzCFw=";

  allowOutdatedCrates = [
    "h2@0.3"
    "rustls@0.21"
    "rustls@0.22"
    "rustls-webpki@0.101"
    "rustls-webpki@0.102"
    "webpki-roots@0.25"
  ];

  nativeBuildInputs = [
    rustCrates.openssl_0_10
    rustCrates.ring_0_17
    rustCrates.webpki-roots_0_26
    protobuf
    pkg-config
  ];

  buildInputs = [
    openssl
  ];

  doCheck = false;

  doInstallCheck = true;
  installCheckPhase = ''
    $out/bin/teller --version 2>&1 | grep ${version};
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    homepage = "https://github.com/tellerops/teller/";
    description = "Cloud native secrets management for developers";
    mainProgram = "teller";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      cameronraysmith
      wahtique
    ];
  };
}
