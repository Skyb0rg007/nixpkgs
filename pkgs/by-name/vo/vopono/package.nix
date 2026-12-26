{
  lib,
  fetchCrate,
  rustCrates,
  rustPlatform,
  pkg-config,
  aws-lc,
  zstd,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "vopono";
  version = "1.0.1";

  src = fetchCrate {
    inherit (finalAttrs) pname version;
    hash = "sha256-hYrA6A0pB8WW+/Q3gaBKBQ4pJp7kNvt+nRh66l14SRg=";
  };

  cargoHash = "sha256-vCHYYUXLhVZq09GPEBEtyumgJEMPqDTKuv7HIY65ToM=";

  nativeBuildInputs = [
    rustCrates.quinn-proto_0_11
    rustCrates.rustls_0_23
    rustCrates.webpki-root-certs_1
    pkg-config
  ];

  buildInputs = [
    aws-lc
    zstd
  ];

  meta = {
    description = "Run applications through VPN connections in network namespaces";
    homepage = "https://github.com/jamesmcm/vopono";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.linux;
    maintainers = [ lib.maintainers.romildo ];
    mainProgram = "vopono";
  };
})
