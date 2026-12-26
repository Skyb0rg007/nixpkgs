{
  lib,
  stdenv,
  fetchCrate,
  rustCrates,
  rustPlatform,
  openssl,
  pkg-config,
  libiconv,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "duckscript_cli";
  version = "0.11.1";

  src = fetchCrate {
    inherit (finalAttrs) pname version;
    hash = "sha256-afxzZkmmYnprUBquH681VHMDs3Co9C71chNoKbu6lEY=";
  };

  allowOutdatedCrates = [
    "rustls@0.22"
    "rustls-webpki@0.102"
  ];

  nativeBuildInputs = [
    rustCrates.openssl_0_10
    rustCrates.ring_0_17
    rustCrates.webpki-roots_0_26
    pkg-config
  ];

  buildInputs = [
    openssl
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    libiconv
  ];

  cargoHash = "sha256-ft6EUajAj+Zw3cEhdajwwHAaMaUf+/vtTuUYni8E+o0=";

  meta = {
    description = "Simple, extendable and embeddable scripting language";
    homepage = "https://github.com/sagiegurari/duckscript";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ mkg20001 ];
    mainProgram = "duck";
  };
})
