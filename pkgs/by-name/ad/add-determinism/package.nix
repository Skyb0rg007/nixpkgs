{
  lib,
  rustPlatform,
  fetchCrate,
  pkg-config,
  zlib,
  stdenv,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "add-determinism";
  version = "0.7.3";

  src = fetchCrate {
    inherit (finalAttrs) pname version;
    hash = "sha256-q61fZTIFDv2oOLsDlR7QiAAMFcT+wt1vTVyzlZFsHNE=";
  };

  cargoHash = "sha256-1YbswU8Vr6U7C2fV6pGw8fFOSUFXvLq+ELriqmSSb28=";

  postInstall = ''
    ln -s add-det $out/bin/add-determinism
  '';

  doCheck = !stdenv.hostPlatform.isDarwin; # it seems to be running forever on darwin

  nativeBuildInputs = [
    pkg-config
  ];

  buildInputs = [
    zlib
  ];

  meta = {
    description = "Build postprocessor to reset metadata fields for build reproducibility";
    homepage = "https://github.com/keszybz/add-determinism";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [
      Emin017
      sharzy
    ];
    platforms = lib.platforms.all;
    mainProgram = "add-det";
  };
})
