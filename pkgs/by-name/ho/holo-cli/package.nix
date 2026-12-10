{
  lib,
  rustPlatform,
  fetchFromGitHub,

  stdenv,
  replaceVars,

  cmake,
  pkg-config,
  protobuf,

  pcre2,

  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "holo-cli";
  version = "0.5.0-unstable-2026-04-06";

  src = fetchFromGitHub {
    owner = "holo-routing";
    repo = "holo-cli";
    rev = "dc7ed8ef8d849e6d59cc910d3315fa8bf613dcfb";
    hash = "sha256-foLMVgWgz1jJTpc6DHdd/u9bzlrmqZmYwXlSFo3yV78=";
  };

  cargoHash = "sha256-77aUfXcnVQLVEKQuUdBZ4k5/3rOoe9PvGC0AlJS0UJc=";

  postPatch = lib.optionalString stdenv.hostPlatform.isDarwin ''
    pushd $cargoDepsCopy/*/libyang4-sys-*
    patch -p1 < ${
      replaceVars ./libyang4-sys.patch {
        PCRE2_INCLUDE_DIRS = "${lib.getInclude pcre2}/include";
        PCRE2_LIBRARIES = "${lib.getLib pcre2}/lib/libpcre2-8${stdenv.hostPlatform.extensions.sharedLibrary}";
      }
    }
    popd
  '';

  # Use rust nightly features
  env.RUSTC_BOOTSTRAP = 1;

  nativeBuildInputs = [
    cmake
    pkg-config
    protobuf
  ];

  buildInputs = [
    pcre2
  ];

  passthru.updateScript = nix-update-script { extraArgs = [ "--version=branch" ]; };

  meta = {
    description = "Holo` Command Line Interface";
    homepage = "https://github.com/holo-routing/holo-cli";
    license = lib.licenses.mit;
    mainProgram = "holo-cli";
    maintainers = with lib.maintainers; [ themadbit ];
    platforms = lib.platforms.all;
    teams = with lib.teams; [ ngi ];
  };
})
