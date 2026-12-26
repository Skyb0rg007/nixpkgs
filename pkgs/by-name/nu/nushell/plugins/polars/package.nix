{
  stdenv,
  lib,
  rustCrates,
  rustPlatform,
  aws-lc,
  libgit2,
  openssl,
  zstd,
  nushell,
  pkg-config,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "nu_plugin_polars";
  inherit (nushell)
    version
    src
    cargoHash
    ;

  __structuredAttrs = true;

  nativeBuildInputs = [
    rustCrates.h2_0_4
    rustCrates.openssl_0_10
    rustCrates.quinn-proto_0_11
    rustCrates.rustls_0_23
    rustCrates.webpki-root-certs_1
    rustCrates.webpki-roots_1
    pkg-config
  ]
  ++ lib.optionals stdenv.cc.isClang [ rustPlatform.bindgenHook ];
  buildInputs = [
    aws-lc
    libgit2
    openssl
    zstd
  ];

  buildAndTestSubdir = "crates/nu_plugin_polars";

  checkFlags = [ "--skip=dataframe::command::core::to_repr::test::test_examples" ];

  passthru.updateScript = nix-update-script {
    # Skip the version check and only check the hash because we inherit version from nushell.
    extraArgs = [ "--version=skip" ];
  };

  meta = {
    description = "Nushell dataframe plugin commands based on polars";
    mainProgram = "nu_plugin_polars";
    homepage = "https://github.com/nushell/nushell/tree/${finalAttrs.version}/crates/nu_plugin_polars";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ joaquintrinanes ];
  };
})
