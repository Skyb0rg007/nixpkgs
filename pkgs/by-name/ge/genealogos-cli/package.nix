{
  lib,
  rustCrates,
  rustPlatform,
  fetchFromGitHub,

  pkg-config,
  aws-lc,
  openssl,
  crate ? "cli",
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "genealogos-${crate}";
  version = "1.1.1";

  src = fetchFromGitHub {
    owner = "tweag";
    repo = "genealogos";
    tag = "v${finalAttrs.version}";
    hash = "sha256-IUlWflWZ3GDN3um0eUhuM6pSqFrMl5Dvr5C0XSFyUVI=";
    # Genealogos' fixture tests contain valid nix store paths, and are thus incompatible with a fixed-output-derivation.
    # To avoid this, we just remove the tests
    postFetch = ''
      rm -r $out/genealogos/tests/
    '';
  };

  cargoHash = "sha256-THoFqfni+R8kenKRkQnCXJIrVoQpZlzGJQjcxDjnCYY=";

  cargoBuildFlags = [
    "-p"
    "genealogos-${crate}"
  ];

  allowOutdatedCrates = [ "h2@0.3" ];

  nativeBuildInputs = [
    rustCrates.h2_0_4
    rustCrates.quinn-proto_0_11
    rustCrates.rustls_0_23
    rustCrates.webpki-root-certs_1
    pkg-config
  ];
  buildInputs = [
    aws-lc
    openssl
  ];

  # Since most tests were removed, just skip testing
  doCheck = false;

  meta = {
    description = "Nix sbom generator";
    homepage = "https://github.com/tweag/genealogos";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ erin ];
    changelog = "https://github.com/tweag/genealogos/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    mainProgram =
      {
        api = "genealogos-api";
        cli = "genealogos";
      }
      .${crate};
    platforms = lib.platforms.unix;
  };
})
