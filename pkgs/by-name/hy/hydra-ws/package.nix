{
  lib,
  hydra,
  rustCrates,
  rustPlatform,
  pkg-config,
  protobuf,
  rust-jemalloc-sys,
  aws-lc,
  nixosTests,
  withOtel ? false,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "hydra-ws";
  inherit (hydra) version src;
  __structuredAttrs = true;

  inherit (hydra) cargoDeps;

  cargoBuildFlags = [
    "--package"
    "hydra-ws"
  ];

  buildFeatures = lib.optionals withOtel [
    "otel"
  ];

  nativeBuildInputs = [
    rustCrates.h2_0_4
    rustCrates.quinn-proto_0_11
    rustCrates.rustls_0_23
    rustCrates.webpki-root-certs_1
    rustCrates.webpki-roots_1
    pkg-config
    protobuf
  ];

  buildInputs = [
    protobuf
    rust-jemalloc-sys
    aws-lc
  ];

  # The unit tests spin up a PostgreSQL instance, which is not available in the
  # sandbox.
  doCheck = false;

  passthru.tests = { inherit (nixosTests) hydra; };

  meta = {
    description = "WebSocket server streaming build logs for the Hydra web interface";
    homepage = "https://github.com/NixOS/hydra";
    license = lib.licenses.gpl3Only;
    mainProgram = "hydra-ws";
    maintainers = with lib.maintainers; [
      conni2461
      das_j
      helsinki-Jo
      mindavi
    ];
    platforms = lib.platforms.linux;
  };
})
