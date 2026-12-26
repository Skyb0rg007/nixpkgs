{
  lib,
  fetchFromGitHub,
  rustCrates,
  rustPlatform,
  pkg-config,
  openssl,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "hiksink";
  version = "1.2.1";

  src = fetchFromGitHub {
    owner = "CornerBit";
    repo = "hiksink";
    rev = finalAttrs.version;
    sha256 = "sha256-k/cBCc7DywyBbAzCRCHdrOVmo+QVCsSgDn8hcyTIUI8=";
  };

  cargoHash = "sha256-P5h0jYSSy6i30g93Jor98vOmniJCA4eMyQkI8TLfbN8=";

  allowOutdatedCrates = [
    "h2@0.3"
    "ring@0.16"
    "rustls@0.19"
  ];

  nativeBuildInputs = [
    rustCrates.openssl_0_10
    pkg-config
  ];

  buildInputs = [
    openssl
  ];

  meta = {
    description = "Tool to convert Hikvision camera events to MQTT";
    homepage = "https://github.com/CornerBit/HikSink";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ fab ];
    mainProgram = "hik_sink";
  };
})
