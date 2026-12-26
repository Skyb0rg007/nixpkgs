{
  lib,
  fetchFromGitHub,
  rustCrates,
  rustPlatform,
  openssl,
  pkg-config,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "eludris";
  version = "0.3.3";

  src = fetchFromGitHub {
    owner = "eludris";
    repo = "eludris";
    rev = "v${finalAttrs.version}";
    hash = "sha256-TVYgimkGUSITB3IaMlMd10PWomqyJRvONvJwiW85U4M=";
  };

  cargoHash = "sha256-JpXjnkZHz12YxgTSqTcWdQTkrMugP7ZGw48145BeBZk=";

  cargoBuildFlags = [
    "--package"
    "eludris"
  ];
  cargoTestFlags = [
    "--package"
    "eludris"
  ];
  buildInputs = [ openssl ];
  allowOutdatedCrates = [
    "h2@0.3"
    "ring@0.16"
    "rustls@0.20"
    "rustls@0.21"
    "rustls-webpki@0.100"
    "webpki-roots@0.22"
  ];

  nativeBuildInputs = [
    rustCrates.openssl_0_10
    pkg-config
  ];

  meta = {
    description = "Simple CLI to help you with setting up and managing your Eludris instance";
    mainProgram = "eludris";
    homepage = "https://github.com/eludris/eludris/tree/main/cli";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ ooliver1 ];
  };
})
