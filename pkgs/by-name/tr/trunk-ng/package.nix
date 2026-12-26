{
  lib,
  stdenv,
  rustCrates,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  openssl,
  libiconv,
  zstd,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "trunk-ng";
  version = "0.17.16";

  src = fetchFromGitHub {
    owner = "ctron";
    repo = "trunk";
    rev = "v${finalAttrs.version}";
    hash = "sha256-SnE0z9Wa4gtX/ts0vG9pYnnxumILHTSV9/tVYkCHFck=";
  };

  allowOutdatedCrates = [
    "h2@0.3"
    "rustls@0.21"
    "rustls-webpki@0.101"
    "webpki-roots@0.25"
  ];

  nativeBuildInputs = [
    rustCrates.openssl_0_10
    rustCrates.ring_0_17
    pkg-config
  ];
  buildInputs =
    if stdenv.hostPlatform.isDarwin then
      [
        libiconv
        zstd
      ]
    else
      [
        openssl
        zstd
      ];

  # requires network
  checkFlags = [ "--skip=tools::tests::download_and_install_binaries" ];

  cargoHash = "sha256-jDewjDm7Nh09CkRdPG0/ELn4odz/aaRNg8GegDxK6f8=";

  postPatch = lib.optionalString stdenv.hostPlatform.isLinux ''
    # The version of libc that rustCrates needs does not have ENOATTR anymore
    substituteInPlace $cargoDepsCopy/*/xattr-1.0.1/src/sys/mod.rs \
      --replace-fail '::libc::ENOATTR' '::libc::ENODATA'
  '';

  meta = {
    homepage = "https://github.com/ctron/trunk";
    description = "Build, bundle & ship your Rust WASM application to the web";
    mainProgram = "trunk-ng";
    maintainers = with lib.maintainers; [ ctron ];
    license = lib.licenses.asl20;
  };
})
