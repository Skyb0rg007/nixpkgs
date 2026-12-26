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
  pname = "hhc";
  version = "0.6.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "inradii";
    repo = "hhc";
    tag = finalAttrs.version;
    hash = "sha256-EbH4rW87KYPi20dr5vnwlUl0WNBF3qGs77eTpyhxhhg=";
  };

  cargoHash = "sha256-/4DQeVUaXw15kSmgCgF2aej8z1pz60ruMHuE/efcEtg=";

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
    description = "Tool to inspect and analyze HTTP response headers";
    homepage = "https://github.com/inradii/hhc";
    changelog = "https://github.com/inradii/hhc/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ fab ];
    mainProgram = "hhc";
  };
})
