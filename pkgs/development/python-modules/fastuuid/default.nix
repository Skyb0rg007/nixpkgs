{
  buildPythonPackage,
  fetchPypi,
  hypothesis,
  lib,
  pytestCheckHook,
  rustPlatform,
}:

buildPythonPackage rec {
  pname = "fastuuid";
  version = "0.14.0";
  pyproject = true;

  src = fetchPypi {
    inherit pname version;
    hash = "sha256-F4lH/C+ZWzhJenQXKt7mT964t+wY8qWTTQN2QbomXSY=";
  };

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit pname version src;
    hash = "sha256-PN+ggqEES4GALcivopbOnev2KeNCdubSwGRBTKU7M7Q=";
  };

  nativeBuildInputs = [
    rustPlatform.cargoSetupHook
    rustPlatform.maturinBuildHook
  ];

  pythonImportsCheck = [ "fastuuid" ];

  nativeCheckInputs = [
    hypothesis
    pytestCheckHook
  ];

  disabledTestPaths = [
    "tests/test_benchmarks.py"
  ];

  meta = {
    changelog = "https://github.com/fastuuid/fastuuid/releases/tag/${version}";
    description = "CPython bindings to Rust's UUID library";
    homepage = "https://github.com/fastuuid/fastuuid";
    license = lib.licenses.bsd3;
    maintainers = [ lib.maintainers.dotlambda ];
  };
}
