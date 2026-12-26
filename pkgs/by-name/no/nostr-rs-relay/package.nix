{
  lib,
  stdenv,
  fetchFromGitHub,
  rustCrates,
  rustPlatform,
  openssl,
  pkg-config,
  libiconv,
  protobuf,
  rust-jemalloc-sys,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "nostr-rs-relay";
  version = "0.10.0";
  src = fetchFromGitHub {
    owner = "scsibug";
    repo = "nostr-rs-relay";
    rev = finalAttrs.version;
    hash = "sha256-HNAoCb6NHfSXpz+qDsxeqSiV8ydd4f9/t5JfS5p9af4=";
  };

  cargoHash = "sha256-zLLkAj1Kahkrahru7STSSdyzsLihc3z34c4v5BrFXvU=";

  buildInputs = [
    openssl.dev
    rust-jemalloc-sys
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    libiconv
  ];

  allowOutdatedCrates = [
    "h2@0.3"
    "ring@0.16"
    "rustls@0.20"
    "rustls@0.21"
    "rustls-webpki@0.101"
    "webpki-roots@0.22"
  ];

  nativeBuildInputs = [
    rustCrates.ring_0_17
    pkg-config # for openssl
    protobuf
  ];

  meta = {
    description = "Nostr relay written in Rust";
    homepage = "https://sr.ht/~gheartsfield/nostr-rs-relay/";
    changelog = "https://github.com/scsibug/nostr-rs-relay/releases/tag/${finalAttrs.version}";
    maintainers = with lib.maintainers; [ jurraca ];
    license = lib.licenses.mit;
  };
})
