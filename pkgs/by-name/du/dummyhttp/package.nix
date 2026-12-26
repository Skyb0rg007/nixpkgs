{
  lib,
  fetchFromGitHub,
  rustCrates,
  rustPlatform,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "dummyhttp";
  version = "1.1.2";

  src = fetchFromGitHub {
    owner = "svenstaro";
    repo = "dummyhttp";
    rev = "v${finalAttrs.version}";
    hash = "sha256-J8TOOLTNvm6udkPdYTrjrCX/3D35lXeFDc0H5kki+Uk=";
  };

  cargoHash = "sha256-566hk79oXApJm5p+gEgikV08n19hH1Tk36DvgPuQKLI=";

  nativeBuildInputs = [
    rustCrates.h2_0_4
    rustCrates.quinn-proto_0_11
    rustCrates.rustls_0_23
    rustCrates.webpki-roots_0_26
  ];

  meta = {
    description = "Super simple HTTP server that replies a fixed body with a fixed response code";
    homepage = "https://github.com/svenstaro/dummyhttp";
    license = lib.licenses.mit;
    maintainers = [ ];
    mainProgram = "dummyhttp";
  };
})
