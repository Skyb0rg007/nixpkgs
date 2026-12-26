{
  lib,
  aws-lc,
  fetchFromGitHub,
  nix-update-script,
  pkg-config,
  rustCrates,
  rustPlatform,
  versionCheckHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "hvt";
  version = "0.4.1";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "affolter-engineering";
    repo = "hvt";
    tag = finalAttrs.version;
    hash = "sha256-MMy7EGjMz8m4/fRyS3IU/FQX6QaBR7XA1k8bl9okYoM=";
  };

  cargoHash = "sha256-Dvsv8cCvtX8wLATIOZZCkEQ/imHPxyS8PVz52mn62/8=";

  nativeBuildInputs = [
    rustCrates.quinn-proto_0_11
    rustCrates.rustls_0_23
    rustCrates.webpki-root-certs_1
    pkg-config
  ];

  buildInputs = [ aws-lc ];

  nativeInstallCheckInputs = [ versionCheckHook ];

  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Tool to do HTTP Verb Tampering";
    homepage = "https://github.com/affolter-engineering/hvt";
    changelog = "https://github.com/affolter-engineering/hvt/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ fab ];
    mainProgram = "hvt";
  };
})
