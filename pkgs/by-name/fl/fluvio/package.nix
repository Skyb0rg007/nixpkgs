{
  lib,
  fetchFromGitHub,
  rustCrates,
  rustPlatform,
  perl,
  kubernetes-helm,
  gitMinimal,
  installShellFiles,
  pkg-config,
  zstd,
  openssl,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "fluvio-cli";
  version = "0.18.1";

  src = fetchFromGitHub {
    owner = "fluvio-community";
    repo = "fluvio";
    tag = "v${finalAttrs.version}";
    hash = "sha256-7kGMOAzBGrMOMj4Fyvy9xVwTGEkee5W7JAldbyTV298=";
  };

  cargoHash = "sha256-OAw/nftF63WyE3E+zaVCYYXh37p6HB0ib7WModfXKBA=";

  allowOutdatedCrates = [
    "h2@0.3"
    "rustls@0.22"
    "rustls-webpki@0.102"
  ];

  nativeBuildInputs = [
    rustCrates.openssl_0_10
    rustCrates.quinn-proto_0_11
    rustCrates.rustls_0_23
    rustCrates.webpki-roots_0_26
    # Necessary because of a hard dependency to the openssl-src rust crate
    perl
    kubernetes-helm
    installShellFiles
    # Needed by build.rs scripts
    gitMinimal
    pkg-config
  ];

  buildInputs = [
    zstd
    openssl
  ];

  cargoBuildFlags = [
    "-p"
    "fluvio-cli"
    "-p"
    "fluvio-run"
  ];
  cargoTestFlags = [
    "-p"
    "fluvio-cli"
    "-p"
    "fluvio-run"
  ];

  # Patch to make cargoAuditable work
  postPatch = ''
    substituteInPlace crates/fluvio-cli-common/Cargo.toml \
      --replace-fail '"dep:fluvio-sc-schema"' '"fluvio-sc-schema"'
  '';

  # asset generation
  preBuild = ''
    make -C k8-util/helm package
  '';

  postInstall = ''
    installShellCompletion --cmd fluvio \
      --bash <($out/bin/fluvio completions bash) \
      --fish <($out/bin/fluvio completions fish) \
      --zsh <($out/bin/fluvio completions zsh)
  '';

  meta = {
    description = "Event stream processing for developers";
    homepage = "https://fluvio.io/";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ aporro ];
    mainProgram = "fluvio";
    platforms = lib.platforms.unix;
  };
})
