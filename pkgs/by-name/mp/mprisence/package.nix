{
  lib,
  rustCrates,
  rustPlatform,
  fetchFromGitHub,
  cacert,
  pkg-config,
  dbus,
  openssl,
  aws-lc,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "mprisence";
  version = "1.10.0";

  src = fetchFromGitHub {
    owner = "lazykern";
    repo = "mprisence";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ra7n2Fx5YnfmSL6o9zFpnw4vI+muygpYbj2L82pMP+A=";
  };

  cargoHash = "sha256-BpNPGlO/Ii6rsjOhBUIyMKRh0ElM0hwbhQVBlK8QCWA=";

  # Required for some of the tests
  __darwinAllowLocalNetworking = true;
  nativeCheckInputs = [ cacert ];

  allowOutdatedCrates = [ "h2@0.3" ];

  nativeBuildInputs = [
    rustCrates.h2_0_4
    rustCrates.openssl_0_10
    rustCrates.quinn-proto_0_11
    rustCrates.rustls_0_23
    rustCrates.webpki-root-certs_1
    rustCrates.webpki-roots_0_26
    pkg-config
  ];

  buildInputs = [
    dbus
    openssl
    aws-lc
  ];

  meta = {
    description = "Highly customizable Discord Rich Presence for MPRIS media players on Linux";
    homepage = "https://github.com/lazykern/mprisence";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ toasteruwu ];
    sourceProvenance = with lib.sourceTypes; [ fromSource ];
    mainProgram = "mprisence";
  };
})
