{
  lib,
  rustc,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  rustup,
  openssl,
  stdenv,
  makeWrapper,
  nix-update-script,
  cargo-hack,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "cargo-minimal-versions";
  version = "0.1.40";

  src = fetchFromGitHub {
    owner = "taiki-e";
    repo = "cargo-minimal-versions";
    tag = "v${finalAttrs.version}";
    sha256 = "sha256-Q5gbpB3aomSWFvJvCBr2wo6AYekLLSoeBC7iTftv3KE=";
  };

  cargoHash = "sha256-A7VqQgwnbcgAeZDAbqear7PNjChMtUZLWXHwqFi6U1s=";

  propagatedBuildInputs = [
    cargo-hack
  ];

  __structuredAttrs = true;

  meta = {
    description = "Cargo subcommand for proper use of -Z minimal-versions and -Z direct-minimal-versions";
    mainProgram = "cargo-minimal-versions";
    homepage = "https://github.com/taiki-e/cargo-minimal-versions";
    changelog = "https://github.com/taiki-e/cargo-minimal-versions/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.OR (
      with lib.licenses;
      [
        asl20
        mit
      ]
    );
    maintainers = with lib.maintainers; [ chrjabs ];
  };
})
