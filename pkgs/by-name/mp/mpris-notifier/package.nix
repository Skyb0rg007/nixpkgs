{
  lib,
  rustCrates,
  rustPlatform,
  fetchFromGitHub,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "mpris-notifier";
  version = "0.2.1";

  src = fetchFromGitHub {
    owner = "l1na-forever";
    repo = "mpris-notifier";
    rev = "v${finalAttrs.version}";
    hash = "sha256-JDABuxINYxpxxDPSIdN+GeHU8FqBS6m4dsPDTxRc1Zw=";
  };

  cargoHash = "sha256-lM3co7akhLoFarprbnqladSzK+OkysduEe6uXpAoCwU=";

  nativeBuildInputs = [
    rustCrates.rustls_0_23
    rustCrates.webpki-roots_0_26
  ];

  meta = {
    description = "Dependency-light, highly-customizable, XDG desktop notification generator for MPRIS status changes";
    homepage = "https://github.com/l1na-forever/mpris-notifier";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ leixb ];
    mainProgram = "mpris-notifier";
  };
})
