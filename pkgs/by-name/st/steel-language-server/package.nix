{
  lib,
  rustCrates,
  rustPlatform,
  makeBinaryWrapper,
  steel,
  openssl,
}:
rustPlatform.buildRustPackage {
  pname = "steel-language-server";

  inherit (steel)
    version
    src
    cargoHash
    postPatch
    ;

  env.OPENSSL_NO_VENDOR = 1;

  allowOutdatedCrates = [
    "ring@0.16"
    "rustls@0.20"
  ];

  nativeBuildInputs = [
    rustCrates.rustls_0_23
    rustCrates.webpki-roots_0_26
    makeBinaryWrapper
    rustPlatform.bindgenHook
  ];

  buildInputs = [ openssl ];

  cargoBuildFlags = [
    "--package"
    "steel-language-server"
  ];

  doCheck = false;

  postFixup = ''
    wrapProgram "$out/bin/steel-language-server" --prefix STEEL_SEARCH_PATHS : "${steel}/lib/steel/cogs"
  '';

  meta = steel.meta // {
    description = "Steel language server";
    maintainers = steel.meta.maintainers ++ [ lib.maintainers.higherorderlogic ];
    mainProgram = "steel-language-server";
  };
}
