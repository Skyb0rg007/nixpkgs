{
  comet-gog_kind ? "latest",

  lib,
  stdenv,
  rustCrates,
  rustPlatform,
  fetchFromGitHub,
  protobuf,
  pkg-config,
  sqlite,
  aws-lc,

  meson,
  ninja,
  pkgsCross,
}:

let
  versionInfoTable = {
    "latest" = {
      version = "0.4.1";
      srcHash = "sha256-NK3td9huujLM2sSU/gMPV0Bak+i+6BDwre/z/JNlR1M=";
      cargoHash = "sha256-iOG52ZT1oRjqUVd81UhRdXUgDkIky0qrboZfVJjuoSk=";
    };
    # version pin that is compatible with heroic
    "heroic" = {
      version = "0.2.0";
      srcHash = "sha256-LAEt2i/SRABrz+y2CTMudrugifLgHNxkMSdC8PXYF0E=";
      allowOutdatedCrates = [
        "rustls-webpki@0.102"
        "rustls@0.22"
      ];
      cargoHash = "sha256-SvDE+QqaSK0+4XgB3bdmqOtwxBDTlf7yckTR8XjmMXc=";
    };
  };

  versionInfo = versionInfoTable.${comet-gog_kind};
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "comet-gog";
  inherit (versionInfo) version cargoHash;
  allowOutdatedCrates = versionInfo.allowOutdatedCrates or [ ];

  src = fetchFromGitHub {
    owner = "imLinguin";
    repo = "comet";
    tag = "v${finalAttrs.version}";
    hash = versionInfo.srcHash;
    fetchSubmodules = true;
  };

  # error: linker `aarch64-linux-gnu-gcc` not found
  postPatch = ''
    rm .cargo/config.toml
  '';

  # Resolve protoc from PATH
  # TECHNICALLY, we could remove this, but then we'd be using the vendored precompiled protoc binary...
  env.PROTOC = "protoc";

  nativeBuildInputs = [
    rustCrates.h2_0_4
    rustCrates.quinn-proto_0_11
    rustCrates.rustls_0_23
    rustCrates.webpki-root-certs_1
    pkg-config
    protobuf
  ];

  buildInputs = [
    aws-lc
    sqlite
  ];

  passthru.dummy-service = stdenv.mkDerivation {
    pname = "galaxy-dummy-service";
    inherit (finalAttrs) version src;

    sourceRoot = "${finalAttrs.src.name}/dummy-service";

    nativeBuildInputs = [
      meson
      ninja
      pkgsCross.mingw-msvcrt-x86_64.buildPackages.gcc
    ];

    mesonFlags = [
      "--cross-file meson/x86_64-w64-mingw32.ini"
    ];

    installPhase = ''
      runHook preInstall
      install -D GalaxyCommunication.exe -t "$out"/
      runHook postInstall
    '';
  };

  meta = {
    changelog = "https://github.com/imLinguin/comet/releases/tag/${finalAttrs.src.tag}";
    description = "Open Source implementation of GOG Galaxy's Communication Service";
    homepage = "https://github.com/imLinguin/comet";
    license = lib.licenses.gpl3Plus;
    mainProgram = "comet";
    maintainers = with lib.maintainers; [
      tomasajt
    ];
  };
})
