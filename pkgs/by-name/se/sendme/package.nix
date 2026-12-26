{
  lib,
  fetchFromGitHub,
  rustCrates,
  rustPlatform,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "sendme";
  version = "0.37.2";

  src = fetchFromGitHub {
    owner = "n0-computer";
    repo = "sendme";
    rev = "v${finalAttrs.version}";
    hash = "sha256-SFZzEFBaVOpeS5s9Tx431zuUaXusTiYMsUWRjykaxzM=";
  };

  cargoHash = "sha256-BLAZSDlhcANeadN3HakC7BhUSO8f4TLN8cnZJ5NPu3A=";

  nativeBuildInputs = [
    rustCrates.h2_0_4
    rustCrates.rustls_0_23
    rustCrates.webpki-root-certs_1
    rustCrates.webpki-roots_1
  ];

  # The tests require contacting external servers.
  doCheck = false;

  meta = {
    description = "Tool to send files and directories, based on iroh";
    homepage = "https://iroh.computer/sendme";
    license = with lib.licenses; [
      asl20
      mit
    ];
    maintainers = [ ];
    mainProgram = "sendme";
  };
})
