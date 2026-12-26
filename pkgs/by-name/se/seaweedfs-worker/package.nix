{
  lib,
  rustCrates,
  rustPlatform,
  seaweedfs,
  pkg-config,
  protobuf,
  aws-lc,
  zstd,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  inherit (seaweedfs) version src;
  __structuredAttrs = true;

  pname = "seaweedfs-worker";

  sourceRoot = "${finalAttrs.src.name}/seaweed-worker";

  cargoHash = "sha256-tVmJYbUYv2ivVWPgGMgwgaOSaY0ZqGZvoJZfMUHker8=";

  env.PROTOC = lib.getExe protobuf;

  nativeBuildInputs = [
    rustCrates.h2_0_4
    rustCrates.quinn-proto_0_11
    rustCrates.rustls_0_23
    rustCrates.webpki-root-certs_1
    rustCrates.webpki-roots_1
    protobuf
    pkg-config
  ];

  buildInputs = [
    aws-lc
    zstd
  ];

  meta = {
    inherit (seaweedfs.meta) homepage license maintainers;

    description = "Lance maintenance job worker of Seaweedfs";
    mainProgram = "weed-worker";
  };
})
