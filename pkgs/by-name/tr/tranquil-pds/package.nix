{
  lib,
  fetchFromTangled,
  rustCrates,
  rustPlatform,
  pkg-config,
  openssl,
  zstd,
  sqlite,
  protobuf,
  nixosTests,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "tranquil-pds";
  version = "0.10.0";

  src = fetchFromTangled {
    did = "did:plc:jj6ajj6duxnlthwtnob4qyuv";
    tag = "v${finalAttrs.version}";
    hash = "sha256-awh86cu/Ujvi6iQOswgen4H3AeY37KZjvkgXz7nj1P0=";
  };

  cargoHash = "sha256-G+RjtGBoG9lYFarNEcVFY8i1E7+lQUKRMpWpfNzIkIU=";

  __structuredAttrs = true;

  nativeBuildInputs = [
    rustCrates.h2_0_4
    rustCrates.openssl_0_10
    rustCrates.quinn-proto_0_11
    rustCrates.rustls_0_23
    rustCrates.webpki-root-certs_1
    rustCrates.webpki-roots_0_26
    pkg-config
    protobuf
  ];

  buildInputs = [
    openssl
    zstd
    sqlite
  ];

  # the tranquil test suite has shown itself virtually impossible to complete on most hardware thus stopping reviews.
  # disable the check phase for now
  doCheck = false;

  passthru.tests = { inherit (nixosTests) tranquil-pds; };

  meta = {
    description = "Tranquil ATProto Personal Data Server implementation written in Rust";
    homepage = "https://tangled.org/tranquil.farm/tranquil-pds";
    license = lib.licenses.agpl3Plus;
    maintainers = with lib.maintainers; [
      nelind
      pyrox0
    ];
    mainProgram = "tranquil-server";
  };
})
