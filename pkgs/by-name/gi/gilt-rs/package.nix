{
  lib,
  aws-lc,
  fetchFromGitHub,
  pkg-config,
  rustCrates,
  rustPlatform,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "gilt-rs";
  version = "0.4.0";

  src = fetchFromGitHub {
    owner = "simonhollingshead";
    repo = "gilt-rs";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ulDP/av+WrAiJWs+DJWz3dEtSVeZBAEsJZ4Up0DbYmE=";
  };

  cargoHash = "sha256-jV4yeYnZW0qnw82PBChwarGxCpk7JzeH4ovPHFdBV7k=";

  nativeBuildInputs = [
    rustCrates.h2_0_4
    rustCrates.quinn-proto_0_11
    rustCrates.rustls_0_23
    rustCrates.webpki-root-certs_1
    rustCrates.webpki-roots_0_26
    pkg-config
  ];

  buildInputs = [ aws-lc ];

  __structuredAttrs = true;

  meta = {
    description = "Tool for calculating which UK Gilt will give the best return if held to maturity";
    homepage = "https://github.com/simonhollingshead/gilt-rs";
    license = lib.licenses.mit;
    mainProgram = "gilt";
    maintainers = with lib.maintainers; [ ambroisie ];
  };
})
