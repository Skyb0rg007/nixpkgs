{
  lib,
  rustCrates,
  rustPlatform,
  fetchFromGitHub,
  cmake,
  llvmPackages,
  sqlite,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "ldk-node";
  version = "0-unstable-2026-06-08";

  src = fetchFromGitHub {
    owner = "getAlby";
    repo = "ldk-node";
    rev = "549107b4d731bc9af06b81fbcd65463e3055df16";
    hash = "sha256-7S/+po+a6DkUCnfCrwBMfMnsHzbLcvSiPxEmQc2Hzr0=";
  };

  buildFeatures = [ "uniffi" ];

  cargoHash = "sha256-30eLUzxBiGwQqWOD8MR9eOG8LWM5T8eTQuMTK3bjmV8=";

  # Skip tests because they download bitcoin-core and electrs zip files, and then fail
  doCheck = false;

  allowOutdatedCrates = [
    "h2@0.3"
    "rustls-webpki@0.101"
    "rustls@0.21"
    "webpki-roots@0.25"
  ];

  nativeBuildInputs = [
    rustCrates.h2_0_4
    rustCrates.openssl_0_10
    rustCrates.quinn-proto_0_11
    rustCrates.rustls_0_23
    rustCrates.webpki-roots_1
    cmake
    llvmPackages.clang
    rustPlatform.bindgenHook
  ];

  buildInputs = [ sqlite ];

  # Add CFLAGS to suppress the stringop-overflow error during aws-lc-sys compilation.
  NIX_CFLAGS_COMPILE = "-Wno-error=stringop-overflow";

  meta = {
    description = "Embeds the LDK node implementation compiled as shared library objects";
    homepage = "https://github.com/getAlby/ldk-node";
    changelog = "https://github.com/getAlby/ldk-node/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = with lib.licenses; [
      asl20
      mit
    ];
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [ bleetube ];
  };
})
