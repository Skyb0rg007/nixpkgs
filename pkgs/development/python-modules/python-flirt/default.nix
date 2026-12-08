{
  lib,
  stdenv,
  buildPythonPackage,
  fetchPypi,
  rustPlatform,
  libiconv,
}:

buildPythonPackage (finalAttrs: {
  pname = "python-flirt";
  version = "0.9.10";
  pyproject = true;

  src = fetchPypi {
    pname = "python_flirt";
    inherit (finalAttrs) version;
    hash = "sha256-oEx744JjGru3YxhbYo/npdudao42zW+8l043+WaaP/4=";
  };

  nativeBuildInputs = with rustPlatform; [
    cargoSetupHook
    maturinBuildHook
  ];

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs) pname version src;
    hash = "sha256-xzY6Ar4dlDuFhtCd4LFslbL5CuHpieeNj0PXxS3zcm4=";
  };
  buildInputs = lib.optionals stdenv.hostPlatform.isDarwin [ libiconv ];

  pythonImportsCheck = [ "flirt" ];

  meta = {
    description = "Python library for parsing, compiling, and matching Fast Library Identification and Recognition Technology (FLIRT) signatures";
    homepage = "https://github.com/williballenthin/lancelot/tree/master/pyflirt";
    license = lib.licenses.asl20;
    maintainers = [ ];
  };
})
