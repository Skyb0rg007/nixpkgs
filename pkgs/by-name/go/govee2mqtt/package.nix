{
  rustCrates,
  rustPlatform,
  lib,
  fetchFromGitHub,
  openssl,
  pkg-config,
  sqlite,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "govee2mqtt";
  version = "2026.03.25-ab9deb66";

  src = fetchFromGitHub {
    owner = "wez";
    repo = "govee2mqtt";
    tag = finalAttrs.version;
    hash = "sha256-APGvE5BIYgZtAWbM9DGJFuGyI3715g8Gyxou8uhspdM=";
  };

  cargoPatches = [
    ./dont-vendor-openssl.diff
  ];

  postPatch = ''
    substituteInPlace src/service/http.rs \
      --replace '"assets"' '"${placeholder "out"}/share/govee2mqtt/assets"'
  '';

  cargoHash = "sha256-XIdWxhyARhAHV0IZXOHOl4mHFS5/4Is74B4615jYeDs=";

  nativeBuildInputs = [
    rustCrates.h2_0_4
    rustCrates.openssl_0_10
    rustCrates.quinn-proto_0_11
    rustCrates.rustls_0_23
    rustCrates.webpki-root-certs_1
    pkg-config
  ];

  buildInputs = [
    openssl
    sqlite
  ];

  postInstall = ''
    mkdir -p $out/share/govee2mqtt/
    cp -r assets $out/share/govee2mqtt/
  '';

  meta = {
    description = "Connect Govee lights and devices to Home Assistant";
    homepage = "https://github.com/wez/govee2mqtt";
    changelog = "https://github.com/wez/govee2mqtt/blob/${finalAttrs.version}/addon/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      SuperSandro2000
      niklaskorz
    ];
    mainProgram = "govee";
  };
})
