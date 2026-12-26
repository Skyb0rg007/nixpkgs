{
  lib,
  fetchFromGitHub,
  rustCrates,
  rustPlatform,
  writeShellScriptBin,

  # nativeBuildInputs
  pkg-config,
  protobuf,

  # buildInputs
  fontconfig,
  libgit2,
  openssl,
  sqlite,
  zstd,

  redis,
  versionCheckHook,
  nix-update-script,
}:
rustPlatform.buildRustPackage rec {
  pname = "golem";
  version = "1.5.10";

  src = fetchFromGitHub {
    owner = "golemcloud";
    repo = "golem";
    tag = "v${version}";
    hash = "sha256-6a+OTIKDuo9ievCypGV/3jg4dNqMIHAC/EwYVTAaLUg=";
  };

  # Taker from https://github.com/golemcloud/golem/blob/v1.0.26/Makefile.toml#L399
  postPatch = ''
    # Upstream requires exact versions, but use the ones from rustCrates
    substituteInPlace $cargoDepsCopy/*/ignite-v2-client-*/Cargo.toml \
      --replace-fail '"=0.23.37"' '"0.23.37"'
    substituteInPlace Cargo.toml \
      --replace-fail 'openssl = "=' 'openssl = "' \
      --replace-fail 'openssl-sys = "=' 'openssl-sys = "'

    grep -rl --include 'Cargo.toml' '0\.0\.0' | xargs sed -i "s/0\.0\.0/${version}/g"
  '';

  # shadow_rs (used by golem-common) shells out to `git describe` during
  # build.rs execution. The unpacked archive has no .git directory, so
  # provide a stub `git` that returns the current tag.
  gitStub = writeShellScriptBin "git" ''
    case "$1" in
      describe) echo "v${version}"; exit 0 ;;
    esac
    exec /bin/git "$@"
  '';

  allowOutdatedCrates = [
    "h2@0.3"
    "rustls@0.21"
    "rustls-webpki@0.101"
  ];

  nativeBuildInputs = [
    rustCrates.h2_0_4
    rustCrates.openssl_0_10
    rustCrates.quinn-proto_0_11
    rustCrates.rustls_0_23
    rustCrates.webpki-root-certs_1
    rustCrates.webpki-roots_0_26
    pkg-config
    protobuf
    rustPlatform.bindgenHook
    gitStub
  ];

  buildInputs = [
    fontconfig
    libgit2
    (lib.getDev openssl)
    sqlite
    zstd
  ];

  cargoHash = "sha256-MmMaeRA+4W78UBtj0G3UW2IgLJW1R5FrrvyGqU/YoCc=";

  # Tests are failing in the sandbox because of some redis integration tests
  doCheck = false;
  checkInputs = [ redis ];

  nativeInstallCheckInputs = [
    versionCheckHook
  ];
  versionCheckProgram = [ "${placeholder "out"}/bin/golem-cli" ];
  doInstallCheck = true;

  passthru = {
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Open source durable computing platform that makes it easy to build and deploy highly reliable distributed systems";
    changelog = "https://github.com/golemcloud/golem/releases/tag/${src.tag}";
    homepage = "https://www.golem.cloud/";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ kmatasfp ];
    mainProgram = "golem-cli";
  };
}
