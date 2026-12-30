{
  lib,
  rustCrates,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  libsodium,
  sqlite,
  zstd,
  nix-update-script,
  testers,
  rustdesk-server,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "rustdesk-server";
  version = "1.1.16";

  src = fetchFromGitHub {
    owner = "rustdesk";
    repo = "rustdesk-server";
    tag = finalAttrs.version;
    hash = "sha256-BUXds+MSlOUzH5X0K3RDEoTVU4gmE5vKtQrp/c1gMfQ=";
    fetchSubmodules = true;
  };

  cargoHash = "sha256-mC4Ca8h87CZOiHdQPb9+Z+GoY3hXILvGcBABT7kgz40=";

  # This rustls-platform-verifier needs the std feature of rustls-webpki 0.102, but does not enable
  # it. The old rustls did that, but the one from nixpkgs uses rustls-webpki 0.103.
  postPatch = ''
    substituteInPlace $cargoDepsCopy/source-registry-*/rustls-platform-verifier-0.3.4/Cargo.toml \
      --replace-fail 'package = "rustls-webpki"' 'package = "rustls-webpki"
    features = ["std"]'
  '';

  allowOutdatedCrates = [
    "h2@0.3"
    "ring@0.16"
    "rustls@0.20"
    "rustls@0.21"
    "rustls-webpki@0.101"
    "rustls-webpki@0.102"
    "webpki-roots@0.22"
    "webpki-roots@0.25"
  ];

  nativeBuildInputs = [
    rustCrates.openssl_0_10
    rustCrates.rustls_0_23
    rustCrates.webpki-roots_0_26
    pkg-config
  ];

  buildInputs = [
    libsodium
    sqlite
    zstd
  ];

  passthru = {
    updateScript = nix-update-script { };
    tests.version = testers.testVersion {
      inherit (finalAttrs) version;
      package = rustdesk-server;
      command = "hbbr --version";
    };
  };

  meta = {
    description = "RustDesk Server Program";
    homepage = "https://github.com/rustdesk/rustdesk-server";
    changelog = "https://github.com/rustdesk/rustdesk-server/releases/tag/${finalAttrs.version}";
    license = lib.licenses.agpl3Only;
    platforms = lib.platforms.unix;
    maintainers = [ ];
  };
})
