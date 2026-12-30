{
  lib,
  rustCrates,
  rustPlatform,
  fetchCrate,
  fetchFromGitHub,
  wrapGAppsHook4,
  pkg-config,
  fuse3,
  glib,
  gtk4,
  hicolor-icon-theme,
  libadwaita,
  oniguruma,
  pango,
  webkitgtk_6_0,
  nix-update-script,
  nixosTests,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "oku";
  version = "0.1.1";

  src = fetchFromGitHub {
    owner = "okubrowser";
    repo = "oku";
    tag = "v${finalAttrs.version}";
    hash = "sha256-utbey8DFXUWU6u2H2unNjCHE3/bwhPdrxAOApC+unGA=";
  };

  # Avoiding optimizations for reproducibility
  prePatch = ''
    substituteInPlace .cargo/config.toml \
      --replace-fail '"-C", "target-cpu=native", ' ""
  '';

  cargoHash = "sha256-rwf9jdr+RDpUcTEG7Xhpph0zuyz6tdFx6hWEZRuxkTY=";

  # Older versions do not compile with the quinn-proto from nixpkgs
  cargoLockOverrides = [
    (fetchCrate {
      pname = "quinn";
      version = "0.11.7";
      hash = "sha256-xrnGceTnicUVpH6WIif00mm6llfNbNYC5M5zKA1xn14=";
    })
  ];

  # This rustls-platform-verifier needs the std feature of rustls-webpki 0.102, but does not enable
  # it. The old rustls did that, but the one from nixpkgs uses rustls-webpki 0.103.
  postPatch = ''
    substituteInPlace $cargoDepsCopy/source-registry-*/rustls-platform-verifier-0.3.4/Cargo.toml \
      --replace-fail 'package = "rustls-webpki"' 'package = "rustls-webpki"
    features = ["std"]'
  '';

  allowOutdatedCrates = [
    "h2@0.3"
    "ring@0.16"
    "rustls-webpki@0.101"
    "rustls-webpki@0.102"
    "webpki-roots@0.25"
  ];

  nativeBuildInputs = [
    rustCrates.h2_0_4
    rustCrates.quinn-proto_0_11
    rustCrates.rustls_0_23
    rustCrates.webpki-roots_0_26
    wrapGAppsHook4
    pkg-config
  ];

  buildInputs = [
    fuse3
    glib
    gtk4
    hicolor-icon-theme
    libadwaita
    oniguruma
    pango
    webkitgtk_6_0
  ];

  # use system oniguruma since the bundled one fails to build with gcc15
  env.RUSTONIG_SYSTEM_LIBONIG = 1;

  # the program expects icons to be installed but the
  # program does not install them itself, nor its
  # desktop entry and AppStream metainfo
  postInstall = ''
    mkdir -p $out/share/icons
    cp -r ${finalAttrs.src}/data/hicolor $out/share/icons
    install -Dm644 data/io.github.OkuBrowser.oku.desktop -t $out/share/applications
    install -Dm644 data/io.github.OkuBrowser.oku.metainfo.xml -t $out/share/metainfo
  '';

  passthru = {
    updateScript = nix-update-script { };
    tests = { inherit (nixosTests) oku; };
  };

  meta = {
    description = "Browser for the Oku Network and Peer-to-peer sites";
    homepage = "https://github.com/okubrowser/oku";
    changelog = "https://github.com/OkuBrowser/oku/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.agpl3Plus;
    maintainers = with lib.maintainers; [ ethancedwards8 ];
    teams = with lib.teams; [ ngi ];
    mainProgram = "oku";
    platforms = lib.platforms.linux;
  };
})
