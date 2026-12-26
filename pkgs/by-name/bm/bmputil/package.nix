{
  blackmagic,
  lib,
  stdenv,
  fetchFromCodeberg,
  rustCrates,
  rustPlatform,
  versionCheckHook,
  udevCheckHook,
  pkg-config,
  aws-lc,
  oniguruma,
  udev,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "bmputil";
  version = "1.2.0";

  src = fetchFromCodeberg {
    owner = "blackmagic-debug";
    repo = "bmputil";
    tag = "v${finalAttrs.version}";
    hash = "sha256-WX26rDFLWtEG/BvVwPjsY3X1ebvNseEpdgJRGMynyBo=";
  };

  cargoHash = "sha256-Uj+TLD1SGx5lFFhSDKRr6iMg4QnjgE1+1KbXTi/5iCI=";

  nativeBuildInputs = [
    rustCrates.h2_0_4
    rustCrates.quinn-proto_0_11
    rustCrates.rustls_0_23
    rustCrates.webpki-root-certs_1
    pkg-config
  ];

  buildInputs = [
    aws-lc
    oniguruma
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    udev
  ];

  postInstall = ''
    install -Dm 444 ${blackmagic.src}/driver/99-blackmagic-plugdev.rules $out/lib/udev/rules.d/99-blackmagic-plugdev.rules
  '';

  nativeInstallCheckInputs = [
    versionCheckHook
    udevCheckHook
  ];
  doInstallCheck = true;

  meta = {
    description = "Black Magic Probe companion utility";
    homepage = "https://codeberg.org/blackmagic-debug/bmputil";
    license = with lib.licenses; [
      mit
      asl20
    ];
    mainProgram = "bmputil-cli";
    maintainers = [
      lib.maintainers.shimun
      lib.maintainers.karstx
    ];
  };
})
