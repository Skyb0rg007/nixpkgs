{
  lib,
  buildPackages,
  fetchFromGitHub,
  openssl,
  pkg-config,
  protobuf,
  rustCrates,
  rustPlatform,
  version ? "0.7.1",
  hash ? "sha256-7meBYUN7sG1OAtMEm6I66+ptf4EfsbA+dm5/4P3IRV4=",
  cargoHash ? "sha256-4cFuasH2hvrnzTBTFifHEMtXZKsBv7OVpuwPlV19GGw=",
}:

rustPlatform.buildRustPackage rec {
  pname = "fedimint";
  inherit version;

  src = fetchFromGitHub {
    owner = "fedimint";
    repo = "fedimint";
    rev = "v${version}";
    inherit hash;
  };

  inherit cargoHash;

  # This rustls-platform-verifier needs the std feature of rustls-webpki 0.102, but does not enable
  # it. The old rustls did that, but the one from nixpkgs uses rustls-webpki 0.103.
  postPatch = ''
    substituteInPlace $cargoDepsCopy/source-registry-*/rustls-platform-verifier-0.5.0/Cargo.toml \
      --replace-fail 'package = "rustls-webpki"' 'package = "rustls-webpki"
    features = ["std"]'
  '';

  allowOutdatedCrates = [
    "h2@0.3"
    "ring@0.16"
    "rustls@0.21"
    "rustls-webpki@0.101"
    "rustls-webpki@0.102"
    "webpki-roots@0.25"
  ];

  nativeBuildInputs = [
    rustCrates.h2_0_4
    rustCrates.quinn-proto_0_11
    rustCrates.rustls_0_23
    rustCrates.webpki-root-certs_0_26
    rustCrates.webpki-roots_0_26
    protobuf
    pkg-config
    rustPlatform.bindgenHook
  ];

  buildInputs = [
    openssl
  ];

  outputs = [
    "out"
    "fedimintCli"
    "fedimint"
    "gateway"
    "gatewayCli"
    "devimint"
  ];

  postInstall = ''
    mkdir -p $fedimint/bin $fedimintCli/bin $gateway/bin $gatewayCli/bin $devimint/bin

    # delete fuzzing targets and other binaries no one cares about
    binsToKeep=(fedimint-cli fedimint-dbtool recoverytool fedimintd gatewayd gateway-cli devimint)
    keepPattern=$(printf "|%s" "''${binsToKeep[@]}")
    keepPattern=''${keepPattern:1}
    find "$out/bin" -maxdepth 1 -type f | grep -Ev "(''${keepPattern})" | xargs rm -f

    cp -a $releaseDir/fedimint-cli  $fedimintCli/bin/
    cp -a $releaseDir/fedimint-dbtool  $fedimintCli/bin/
    cp -a $releaseDir/fedimint-recoverytool  $fedimintCli/bin/

    cp -a $releaseDir/fedimintd  $fedimint/bin/

    cp -a $releaseDir/gateway-cli $gatewayCli/bin/

    cp -a $releaseDir/gatewayd $gateway/bin/

    cp -a $releaseDir/devimint $devimint/bin/
  '';

  env = {
    PROTOC = "${buildPackages.protobuf}/bin/protoc";
    PROTOC_INCLUDE = "${protobuf}/include";
    OPENSSL_DIR = openssl.dev;

    FEDIMINT_BUILD_FORCE_GIT_HASH = "0000000000000000000000000000000000000000";
  };

  # currently broken, will require some upstream fixes
  doCheck = false;

  meta = {
    description = "Federated E-Cash Mint";
    homepage = "https://github.com/fedimint/fedimint";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ dpc ];
    mainProgram = "fedimint-cli";
  };
}
