{
  lib,
  rustCrates,
  rustPlatform,
  fetchFromGitHub,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "gen-license";
  version = "0.1.4";

  src = fetchFromGitHub {
    owner = "nexxeln";
    repo = "license-generator";
    rev = "${finalAttrs.version}";
    hash = "sha256-VOmt8JXd2+ykhkhupv/I4RfXz9P0eEesW3JGAoXStUI=";
  };

  cargoHash = "sha256-xXzUobB8RMyJOC4lKayE+6SKC7NW1dNWGUUH3i1TaW0=";

  allowOutdatedCrates = [
    "ring@0.16"
    "rustls@0.20"
    "webpki-roots@0.22"
  ];

  nativeBuildInputs = [ rustCrates.checkHook ];

  meta = {
    description = "Create licenses for your projects right from your terminal";
    mainProgram = "gen-license";
    homepage = "https://github.com/nexxeln/license-generator";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.ryanccn ];
  };
})
