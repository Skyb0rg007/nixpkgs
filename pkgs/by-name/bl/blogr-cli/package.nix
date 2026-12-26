{
  lib,
  rustCrates,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  libgit2,
  oniguruma,
  sqlite,
  openssl,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "blogr-cli";
  version = "0.5.1";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "bahdotsh";
    repo = "blogr";
    tag = "v${finalAttrs.version}";
    hash = "sha256-rK1+LkAqti7VfJRKmvDxDtiAHOnnzrDowPDNxF4azDs=";
  };

  cargoHash = "sha256-qRjObQBrJNXCOSQC6nlrxeRQiWbjQ297accEHgCuRLI=";

  nativeBuildInputs = [
    rustCrates.h2_0_4
    rustCrates.openssl_0_10
    rustCrates.quinn-proto_0_11
    rustCrates.rustls_0_23
    rustCrates.webpki-root-certs_1
    rustCrates.webpki-roots_1
    pkg-config
  ];
  buildInputs = [
    libgit2
    oniguruma
    openssl
    sqlite
  ];

  meta = {
    description = "Write, edit, and publish your blog without ever leaving your terminal";
    homepage = "https://github.com/bahdotsh/blogr";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.fnl ];
    mainProgram = "blogr";
  };
})
