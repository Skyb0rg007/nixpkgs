{
  lib,
  fetchFromGitHub,
  gitMinimal,
  rustCrates,
  rustPlatform,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "esp-generate";
  version = "2.1.0";

  src = fetchFromGitHub {
    owner = "esp-rs";
    repo = "esp-generate";
    rev = "v${finalAttrs.version}";
    hash = "sha256-wZZjowdDmj5ObyOsaNCQaqiyE/7lqyWalk4QgMTgDQI=";
  };

  cargoHash = "sha256-I6Cw+6E3FtWdIoPr8iiZoJfFqRczObyXLIIM036Pwpk=";

  nativeBuildInputs = [
    rustCrates.quinn-proto_0_11
    rustCrates.rustls_0_23
    rustCrates.webpki-roots_1
  ];

  nativeCheckInputs = [ gitMinimal ];

  meta = {
    description = "Template generation tool to create no_std applications targeting Espressif's chips";
    homepage = "https://github.com/esp-rs/esp-generate";
    license =
      with lib.licenses;
      OR [
        mit
        asl20
      ];
    maintainers = [ lib.maintainers.eymeric ];
  };
})
