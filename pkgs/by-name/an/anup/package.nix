{
  lib,
  rustCrates,
  rustPlatform,
  fetchFromGitHub,
  sqlite,
  xdg-utils,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "anup";
  version = "0.4.0";

  src = fetchFromGitHub {
    owner = "jonathanlmc";
    repo = "anup";
    tag = finalAttrs.version;
    hash = "sha256-4pXF4p4K8+YihVB9NdgT6bOidmQEgWXUbcbvgXJ0IDA=";
  };

  cargoHash = "sha256-925R5pG514JiA7iUegFkxrDpA3o7T/Ct4Igqqcdo3rw=";

  allowOutdatedCrates = [
    "ring@0.16"
    "rustls@0.18"
    "webpki-roots@0.19"
  ];

  nativeBuildInputs = [ rustCrates.checkHook ];

  buildInputs = [
    sqlite
    xdg-utils
  ];

  meta = {
    homepage = "https://github.com/jonathanlmc/anup";
    description = "Anime tracker for AniList featuring a TUI";
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [ natto1784 ];
    mainProgram = "anup";
  };
})
