{
  lib,
  rustCrates,
  rustPlatform,
  fetchCrate,
  pkg-config,
  libssh2,
  openssl,
  zlib,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "cargo-workspaces";
  version = "0.4.2";

  src = fetchCrate {
    inherit (finalAttrs) pname version;
    hash = "sha256-/h7v5Wq7YsNMVzLHw3QQmcknbjARpI7HFPAUGX72wZ0=";
  };

  cargoHash = "sha256-eaTLKQdz8Kyee7Bhub/OBueteeQ8jY36g4DgqctrToY=";

  allowOutdatedCrates = [
    "h2@0.3"
    "rustls@0.21"
    "rustls-webpki@0.101"
    "webpki-roots@0.25"
  ];

  nativeBuildInputs = [
    rustCrates.openssl_0_10
    rustCrates.ring_0_17
    pkg-config
  ];

  buildInputs = [
    libssh2
    openssl
    zlib
  ];

  env = {
    LIBSSH2_SYS_USE_PKG_CONFIG = true;
  };

  meta = {
    description = "Tool for managing cargo workspaces and their crates, inspired by lerna";
    longDescription = ''
      A tool that optimizes the workflow around cargo workspaces with
      git and cargo by providing utilities to version, publish, execute
      commands and more.
    '';
    homepage = "https://github.com/pksunkara/cargo-workspaces";
    changelog = "https://github.com/pksunkara/cargo-workspaces/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      macalinao
      matthiasbeyer
    ];
    mainProgram = "cargo-workspaces";
  };
})
