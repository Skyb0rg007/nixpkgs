{
  stdenv,
  lib,
  fetchFromGitHub,

  # rust
  rustCrates,
  rustPlatform,
  protobuf,
  rust-jemalloc-sys,

  # nodejs
  fetchYarnDeps,
  yarnConfigHook,
  yarnBuildHook,
  yarnInstallHook,
  patchelf,
  nodejs,

  # meta
  nix-update-script,
  nixosTests,
}:

let
  pname = "quickwit";
  version = "0.9.1";

  src = fetchFromGitHub {
    owner = "quickwit-oss";
    repo = "quickwit";
    tag = "v${version}";
    hash = "sha256-ABSh/g6CU0hu8WJRSPM/vsh0qAVyuHKHRF4rJDHtj/w=";
  };

  quickwit-ui = stdenv.mkDerivation (finalAttrs: {
    pname = "quickwit-ui";
    inherit version;
    src = "${src}/quickwit/quickwit-ui";

    yarnOfflineCache = fetchYarnDeps {
      yarnLock = "${src}/quickwit/quickwit-ui/yarn.lock";
      hash = "sha256-PDADzz4WX0R1McPQYu6BhRnciDjtzgO+fYYmFpq24/g=";
    };

    nativeBuildInputs = [
      yarnConfigHook
      yarnBuildHook
      yarnInstallHook
      nodejs
    ];

    dontStrip = true;
  });
in
rustPlatform.buildRustPackage (finalAttrs: {
  inherit pname version src;

  buildInputs = [ rust-jemalloc-sys ];

  postPatch = ''
    substituteInPlace ./quickwit-ingest/build.rs \
      --replace-fail '.with_protos' '.with_includes(&["."]).with_protos'
    substituteInPlace ./quickwit-codegen/example/build.rs \
      --replace-fail '.with_protos' '.with_includes(&["."]).with_protos'
    substituteInPlace ./quickwit-proto/build.rs \
      --replace-fail '.with_protos' '.with_includes(&["."]).with_protos'
  '';

  sourceRoot = "${src.name}/quickwit";
  cargoHash = "sha256-nLZ3xTkp075qHzmPe4Zpdsn7MBxDHD0RGNkvQgmxAq8=";

  allowOutdatedCrates = [
    "h2@0.3"
    "rustls@0.21"
    "rustls-webpki@0.101"
  ];

  nativeBuildInputs = [
    rustCrates.h2_0_4
    rustCrates.openssl_0_10
    rustCrates.quinn-proto_0_11
    rustCrates.rustls_0_23
    rustCrates.webpki-root-certs_1
    rustCrates.webpki-roots_0_26
  ];

  # matches workflow for building docker images closest
  cargoBuildFlags = [
    "--package=quickwit-cli"
    "--bin=quickwit"
  ];

  preBuild = ''
    mkdir -p quickwit-ui/build
    cp -r ${quickwit-ui}/* quickwit-ui/build
  '';

  env = {
    RUSTFLAGS = "--cfg tokio_unstable";

    CARGO_PROFILE_RELEASE_CODEGEN_UNITS = "1";

    # needed for internal protobuf c wrapper library
    PROTOC = "${protobuf}/bin/protoc";
    PROTOC_INCLUDE = "${protobuf}/include";
  };

  passthru = {
    tests = {
      inherit (nixosTests) quickwit;
    };
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Sub-second search & analytics engine on cloud storage";
    homepage = "https://quickwit.io/";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ happysalada ];
    platforms = lib.platforms.all;
    mainProgram = "quickwit";
  };
})
