{
  lib,
  fetchFromGitHub,
  rustCrates,
  rustPlatform,
  cmake,
  openssl,
  pkg-config,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "rustdress";
  version = "0.6.3";

  src = fetchFromGitHub {
    owner = "niteshbalusu11";
    repo = "rustdress";
    tag = "v${finalAttrs.version}";
    hash = "sha256-vADuzT1q6nzNMtSykhmfaX6SMkWxQHHpKD/NrfWsCgI=";
  };

  cargoHash = "sha256-LyWVuy/b1oaeBL2s1VUXHJefcgg13JqqEh24WSdk5nI=";

  allowOutdatedCrates = [
    "h2@0.3"
    "ring@0.16"
    "rustls@0.20"
    "rustls@0.21"
    "rustls-webpki@0.101"
    "webpki-roots@0.22"
    "webpki-roots@0.25"
  ];

  nativeBuildInputs = [
    rustCrates.h2_0_4
    rustCrates.openssl_0_10
    rustCrates.ring_0_17
    cmake
    pkg-config
  ];
  buildInputs = [
    openssl
  ];

  meta = {
    description = "Self-hosted Lightning Address Server";
    homepage = "https://github.com/niteshbalusu11/rustdress";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ jordan-bravo ];
    mainProgram = "rustdress";
  };
})
