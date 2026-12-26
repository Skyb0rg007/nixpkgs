{
  lib,
  rustCrates,
  rustPlatform,
  fetchFromGitHub,
  nix-update-script,
  oniguruma,
  openssl,
  pkg-config,
  protobuf,
  zstd,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "semtools";
  version = "3.0.1";

  src = fetchFromGitHub {
    owner = "run-llama";
    repo = "semtools";
    tag = "v${finalAttrs.version}";
    hash = "sha256-8vQJd1/EnskcMNN2cfXOQxHeLPh61dypL51KwCLps8Q=";
  };

  cargoHash = "sha256-spllUpCze3ajNZtWVRr9GZLDj7HMi6UIraeEp9XgfK0=";

  allowOutdatedCrates = [
    "h2@0.3"
    "rustls@0.22"
    "rustls-webpki@0.102"
  ];

  nativeBuildInputs = [
    rustCrates.quinn-proto_0_11
    rustCrates.rustls_0_23
    rustCrates.webpki-roots_0_26
    pkg-config
    protobuf
  ];

  buildInputs = [
    oniguruma
    openssl
    zstd
  ];

  checkFlags = [
    # Require network
    "--skip=search::tests"
    "--skip=workspace::tests::test_workspace_save_and_open"
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Semantic search and document parsing tools for the command line";
    homepage = "https://github.com/run-llama/semtools";
    changelog = "https://github.com/run-llama/semtools/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.amadejkastelic ];
  };
})
