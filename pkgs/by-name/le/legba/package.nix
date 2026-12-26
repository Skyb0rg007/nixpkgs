{
  lib,
  rustCrates,
  rustPlatform,
  fetchFromGitHub,
  cmake,
  pkg-config,
  openssl,
  samba,
  sqlite,
  zstd,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "legba";
  version = "0.11.0";

  src = fetchFromGitHub {
    owner = "evilsocket";
    repo = "legba";
    rev = "v${finalAttrs.version}";
    hash = "sha256-iynUReIWebfBkmWxbajsKbdfWSy+fzqF3NNssjtshYY=";
  };

  cargoHash = "sha256-clqOTFUOxZ1yt2YVgVDvsq2MhwMH7/s+jHSwt3buXgU=";

  allowOutdatedCrates = [
    "h2@0.3"
    "rustls@0.21"
    "rustls-webpki@0.101"
    "webpki-roots@0.25"
  ];

  nativeBuildInputs = [
    rustCrates.openssl_0_10
    rustCrates.ring_0_17
    cmake
    pkg-config
  ];
  buildInputs = [
    openssl.dev
    samba
    sqlite
    zstd
  ];

  # Paho C test fails due to permission issue
  doCheck = false;

  meta = {
    description = "Multiprotocol credentials bruteforcer / password sprayer and enumerator";
    homepage = "https://github.com/evilsocket/legba";
    changelog = "https://github.com/evilsocket/legba/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ mikaelfangel ];
    mainProgram = "legba";
  };
})
