{
  lib,
  rustCrates,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  openssl,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "snpguest";
  version = "0.11.0";

  src = fetchFromGitHub {
    owner = "virtee";
    repo = "snpguest";
    tag = "v${finalAttrs.version}";
    hash = "sha256-CHRriFuQEdLFWt01olylc4rakws9i4o42vvaLoQLaCQ=";
  };

  cargoHash = "sha256-2PYyR66q4cdeM6bQ5wcX7dYMseumW/Z+5DyJNNuDxFA=";

  allowOutdatedCrates = [ "h2@0.3" ];

  nativeBuildInputs = [
    rustCrates.openssl_0_10
    rustCrates.ring_0_17
    pkg-config
  ];

  buildInputs = [ openssl ];

  env.OPENSSL_NO_VENDOR = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "CLI tool for interacting with SEV-SNP guest environment";
    homepage = "https://github.com/virtee/snpguest";
    changelog = "https://github.com/virtee/snpguest/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      katexochen
      charludo
    ];
    mainProgram = "snpguest";
    platforms = [ "x86_64-linux" ];
  };
})
