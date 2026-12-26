{
  lib,
  rustCrates,
  rustPlatform,
  fetchFromGitHub,
  protobuf,
  nix-update-script,
  testers,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "talos-pilot";
  version = "0.1.11";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "Handfish";
    repo = "talos-pilot";
    tag = "v${finalAttrs.version}";
    hash = "sha256-d0LZAJufOv72T4lfukAKFEKiZOJNAibHQYXhuhFKbAU=";
  };

  cargoHash = "sha256-Toa5e0euMwUpSMiMH0nJL3KW98voSlUBl3XgvbTvCFo=";

  nativeBuildInputs = [
    rustCrates.h2_0_4
    rustCrates.rustls_0_23
    protobuf
  ];
  passthru = {
    updateScript = nix-update-script { };
    tests.version = testers.testVersion {
      package = finalAttrs.finalPackage;
    };
  };

  meta = {
    description = "Talos TUI for real-time node monitoring, log streaming, etcd health, and diagnostics";
    homepage = "https://github.com/Handfish/talos-pilot";
    changelog = "https://github.com/Handfish/talos-pilot/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ frantathefranta ];
    mainProgram = "talos-pilot";
  };
})
