{
  lib,
  buildPythonPackage,
  fetchPypi,
  rustPlatform,

  # build-system
  cargo,
  rustc,
}:

buildPythonPackage rec {
  pname = "py-rust-stemmers";
  version = "0.1.5";
  pyproject = true;

  src = fetchPypi {
    pname = "py_rust_stemmers";
    inherit version;
    hash = "sha256-6cMQz7XCRw18fIoEhHJZZefKuLEjfhBqCGPVdB2j4fc=";
  };

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit pname version src;
    hash = "sha256-ton9uOTuje2A2ATNp0uNfr/NuXDxtbOPpz0Nie9mACs=";
  };

  build-system = [
    cargo
    rustPlatform.cargoSetupHook
    rustPlatform.maturinBuildHook
    rustc
  ];

  pythonImportsCheck = [ "py_rust_stemmers" ];

  meta = {
    description = "High-performance Python wrapper around the rust-stemmers library, utilizing the Snowball stemming algorithm";
    homepage = "https://github.com/qdrant/py-rust-stemmers";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ GaetanLepage ];
  };
}
