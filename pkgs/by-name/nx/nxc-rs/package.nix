{
  lib,
  aws-lc,
  fetchFromGitHub,
  krb5,
  nix-update-script,
  openssl,
  pkg-config,
  rustCrates,
  rustPlatform,
  sqlite,
  versionCheckHook,
  zlib,
  zstd,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "nxc-rs";
  version = "0.4.9";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "thrive-spectrexq";
    repo = "nxc-rs";
    tag = "v${finalAttrs.version}";
    hash = "sha256-/k+o8G2sMGJbf8lHET3jjwg9KVfEoKDKHD7zY2Hc4/s=";
  };

  cargoHash = "sha256-A2ex+4xuT/CcIZfsyad3RLmmiuwKzDvUkZIfmGgQHKY=";

  nativeBuildInputs = [
    rustCrates.h2_0_4
    rustCrates.openssl_0_10
    rustCrates.quinn-proto_0_11
    rustCrates.rustls_0_23
    rustCrates.webpki-root-certs_1
    krb5
    pkg-config
    rustPlatform.bindgenHook
  ];

  buildInputs = [
    aws-lc
    krb5
    openssl
    sqlite
    zlib
    zstd
  ];

  nativeInstallCheckInputs = [ versionCheckHook ];

  doInstallCheck = true;

  env = {
    LIBSQLITE3_SYS_USE_PKG_CONFIG = true;
    ZSTD_SYS_USE_PKG_CONFIG = true;
  };

  checkFlags = [
    # Test requires raw socket/packet capture
    "--skip=providers::tests::test_provider_debug_redacts_keys"
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Network Execution Toolkit";
    homepage = "https://github.com/thrive-spectrexq/nxc-rs";
    changelog = "https://github.com/thrive-spectrexq/nxc-rs/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.bsd2;
    maintainers = with lib.maintainers; [ fab ];
    mainProgram = "nxc";
  };
})
