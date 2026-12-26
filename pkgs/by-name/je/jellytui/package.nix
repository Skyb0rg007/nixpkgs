{
  lib,
  rustCrates,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  mpv,
  openssl,
  makeWrapper,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "jellytui";
  version = "0.1.5";

  src = fetchFromGitHub {
    owner = "tyrantlink";
    repo = "jellytui";
    rev = "7b10490261672d750af2e3483b88f7daf017afb6";
    hash = "sha256-cMSZDSN2qnTeKL3ZcNVRtS45Xa1kEcps9WpWuWruX/0=";
  };

  cargoLock = {
    lockFile = ./Cargo.lock;
  };

  allowOutdatedCrates = [
    "h2@0.3"
    "rustls@0.21"
    "rustls-webpki@0.101"
    "webpki-roots@0.25"
  ];

  nativeBuildInputs = [
    rustCrates.quinn-proto_0_11
    rustCrates.rustls_0_23
    rustCrates.webpki-roots_0_26
    pkg-config
    makeWrapper
  ];

  buildInputs = [
    openssl
    mpv
  ];

  postPatch = ''
    ln -s ${finalAttrs.cargoDeps.lockFile} Cargo.lock
  '';

  postInstall = ''
    wrapProgram $out/bin/jellytui \
      --prefix PATH : ${lib.makeBinPath [ mpv ]}
  '';

  meta = {
    description = "TUI client for Jellyfin, using mpv";
    homepage = "https://github.com/tyrantlink/jellytui";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ yanek ];
    mainProgram = "jellytui";
  };
})
