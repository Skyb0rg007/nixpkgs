{
  lib,
  fetchFromGitHub,
  rustCrates,
  rustPlatform,
  pkg-config,
  aws-lc,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "cpc";
  version = "5.0.0";

  src = fetchFromGitHub {
    owner = "kasper9n";
    repo = "cpc";
    tag = "v${finalAttrs.version}";
    hash = "sha256-reaKxnWGg3lIUFjCRwaX4HMb+f8371OFKffpBWR48w0=";
  };

  cargoHash = "sha256-DlxJolTdEqeoczIY0utECw1Xjn0LlyMBo6vLwCYhTjA=";

  nativeBuildInputs = [
    rustCrates.h2_0_4
    rustCrates.quinn-proto_0_11
    rustCrates.rustls_0_23
    rustCrates.webpki-root-certs_1
    pkg-config
  ];

  buildInputs = [ aws-lc ];

  meta = {
    mainProgram = "cpc";
    description = "Text calculator with support for units and conversion";
    homepage = "https://github.com/kasper9n/cpc";
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [
      s0me1newithhand7s
    ];
  };
})
