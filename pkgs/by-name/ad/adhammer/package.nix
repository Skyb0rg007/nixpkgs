{
  lib,
  fetchFromGitHub,
  nix-update-script,
  openssl,
  aws-lc,
  pkg-config,
  rustCrates,
  rustPlatform,
  versionCheckHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "adhammer";
  version = "1.7.1";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "icedracon";
    repo = "adhammer";
    tag = "v${finalAttrs.version}";
    hash = "sha256-9QrcLSF8L+RrP2vZK0XiYC0ZsPUiKRhA0K1tkz0oHnQ=";
  };

  cargoHash = "sha256-KOZbpZtxzolBfTtHfU+rthSYAkIPzRdkYDbtTnPV7KU=";

  nativeBuildInputs = [
    rustCrates.openssl_0_10
    rustCrates.quinn-proto_0_11
    rustCrates.rustls_0_23
    rustCrates.webpki-roots_1
    pkg-config
    rustPlatform.bindgenHook
  ];

  buildInputs = [
    openssl
    aws-lc
  ];

  nativeInstallCheckInputs = [ versionCheckHook ];

  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  __darwinAllowLocalNetworking = true;

  meta = {
    description = "Active Directory security-assessment toolkit";
    homepage = "https://github.com/icedracon/adhammer";
    changelog = "https://github.com/icedracon/adhammer/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ fab ];
    mainProgram = "adhammer";
  };
})
