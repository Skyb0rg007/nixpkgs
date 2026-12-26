{
  lib,
  fetchFromCodeberg,
  nix-update-script,
  rustCrates,
  rustPlatform,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "threadcat";
  version = "0.1.2";

  src = fetchFromCodeberg {
    owner = "blinry";
    repo = "threadcat";
    tag = "v${finalAttrs.version}";
    hash = "sha256-AbdxEgnUM5iqFTKrMK2FnFWvELk46PEEWSVAlv1MBzQ=";
  };

  cargoHash = "sha256-F46gEUWcKl1nFS1faXeWJLV0lmCrJhBN3XpOiTcGXEc=";

  nativeBuildInputs = [
    rustCrates.h2_0_4
    rustCrates.quinn-proto_0_11
    rustCrates.rustls_0_23
    rustCrates.webpki-root-certs_1
    rustCrates.webpki-roots_0_26
  ];

  passthru.updateScript = nix-update-script { };

  __structuredAttrs = true;

  meta = {
    description = "Converts a Mastodon thread to Markdown, and downloads all contained media files";
    homepage = "https://codeberg.org/blinry/threadcat";
    license = lib.licenses.gpl3Plus;
    maintainers = [ lib.maintainers.aiyion ];
    mainProgram = "threadcat";
  };
})
