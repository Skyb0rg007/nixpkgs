{
  lib,
  buildPythonPackage,
  pkg-config,
  pydantic-monty_1,
  rustCrates,
  rustPlatform,
  zstd,
}:

buildPythonPackage (finalAttrs: {
  pname = "pydantic-monty-runtime";
  inherit (pydantic-monty_1) version src;
  pyproject = true;

  cargoRoot = "../..";
  sourceRoot = "${finalAttrs.src.name}/crates/monty-runtime";

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs)
      pname
      src
      version
      cargoRoot
      sourceRoot
      ;
    hash = "sha256-QpIaDsQtRFyZcDHv49U2OIC/WBRwFIUa1aKoUCXWv78=";
  };

  # The workspace root is outside of `sourceRoot`, hence not writable
  env.CARGO_TARGET_DIR = "./target";

  nativeBuildInputs = [
    rustCrates.h2_0_4
    rustCrates.rustls_0_23
    rustCrates.webpki-root-certs_1
    pkg-config
    rustPlatform.cargoSetupHook
    rustPlatform.maturinBuildHook
  ];

  buildInputs = [
    zstd
  ];

  nativeCheckInputs = [
    rustPlatform.cargoCheckHook
  ];

  meta = {
    description = "Monty CLI binary — spawned as worker subprocesses by pydantic-monty";
    homepage = "https://github.com/pydantic/monty/blob/main/crates/monty-runtime";
    changelog = "https://github.com/pydantic/monty/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    inherit (pydantic-monty_1.meta) maintainers;
  };
})
