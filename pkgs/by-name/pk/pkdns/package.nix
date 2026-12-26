{
  lib,
  fetchFromGitHub,
  rustCrates,
  rustPlatform,
  nix-update-script,
  versionCheckHook,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "pkdns";
  version = "0.7.1";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "pubky";
    repo = "pkdns";
    tag = "v${finalAttrs.version}";
    hash = "sha256-2bLOl4xDSoNwmGzaaGVmjlzifJjftRID5iSof4D/SfU=";
  };

  cargoHash = "sha256-sbJb+rdrabmbHsv9ijc/APvTtRrZHSrgAlSPzYrgLTc=";

  allowOutdatedCrates = [
    "h2@0.3"
    "ring@0.16"
    "rustls@0.19"
    "webpki-roots@0.21"
  ];

  nativeBuildInputs = [
    rustCrates.h2_0_4
    rustCrates.quinn-proto_0_11
    rustCrates.rustls_0_23
    rustCrates.webpki-roots_0_26
  ];

  # skip tests, which rely on an external network
  checkFlags = [
    "--skip=dns_over_https"
    "--skip=external_ip"
    "--skip=resolution::dns_socket"
    "--skip=resolution::pkd::bootstrap_nodes"
    "--skip=resolution::pkd::pkarr_resolver::tests::pkarr_invalid_packet1"
    "--skip=resolution::pkd::pkarr_resolver::tests::query"
    "--skip=resolution::pkd::query_matcher"
  ];

  passthru.updateScript = nix-update-script { };

  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "--version";
  doInstallCheck = true;

  meta = {
    description = "DNS server resolving pkarr self-sovereign domains";
    homepage = "https://github.com/pubky/pkdns";
    license = [ lib.licenses.mit ];
    maintainers = with lib.maintainers; [ arikgrahl ];
    mainProgram = "pkdns";
    platforms = lib.platforms.unix;
  };
})
