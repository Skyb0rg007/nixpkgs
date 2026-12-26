{
  lib,
  stdenv,
  useMoldLinker,
  applyPatches,
  fetchCrate,
  fetchFromGitHub,
  fetchpatch,
  gitMinimal,
  makeBinaryWrapper,
  cmake,
  installShellFiles,
  rustCrates,
  rustPlatform,
  testers,
  cachix,
  nixVersions,
  aws-lc,
  openssl,
  dbus,
  protobuf,
  sqlite,
  pkg-config,
  glibcLocalesUtf8,
  boehmgc,
  libghostty-vt-0_1,
  zstd,
  llvmPackages,
  nixd,
  bash,
  devenv, # required to run version test
}:

let
  version = "2.4.0";
  devenvNixVersion = "2.35";
  devenvNixRev = "2a2ff1045ef7361212d7eac0c062534538968de6";

  # Patch the source directly to keep Nix's version parseable by nix-bindings.
  devenvNixSrc = applyPatches {
    name = "devenv-nix-${devenvNixVersion}-source";
    src = fetchFromGitHub {
      name = "devenv-nix-${devenvNixVersion}-source";
      owner = "cachix";
      repo = "nix";
      rev = devenvNixRev;
      hash = "sha256-1CSuPNIbGyL2JJjOVg0KU7NWst1yZ6iXGDkiN/3bY5o=";
    };
    # Fix ignored nodiscard results when building the pinned Nix fork on Darwin.
    patches = [
      (fetchpatch {
        url = "https://github.com/cachix/nix/commit/34f5e5824de5025c63895ac64457c3a077548fb4.patch";
        hash = "sha256-bYLhGWpAxyLd50HHt6s7sVlkDEFAJ72Z5fcfWeYxCOo=";
      })
    ];
  };

  nix_components = (nixVersions.nixComponents_git.overrideSource devenvNixSrc).overrideScope (
    finalScope: prevScope: {
      version = devenvNixVersion;
    }
  );
  buildRustPackage = rustPlatform.buildRustPackage.override {
    stdenv = if stdenv.hostPlatform.isLinux then useMoldLinker stdenv else stdenv;
  };
in
buildRustPackage {
  pname = "devenv";
  inherit version;

  src = fetchFromGitHub {
    owner = "cachix";
    repo = "devenv";
    tag = "v${version}";
    hash = "sha256-MCSbrGsgWXod/Qzk4v5tYO/fev1d5OcEGZ2vzVAvMfQ=";
  };

  cargoHash = "sha256-ed2k0D5tp7tlvpqXdxr4uGJozI2gvW1Dvz1SSJDR4NI=";

  # Cargo needs this to update the crates from rustCrates, but does not build it.
  cargoLockOverrides = [
    (fetchCrate {
      pname = "ahash";
      version = "0.7.8";
      hash = "sha256-D43Jl8u6whdTlYIi/IEvHe+jUXJPDIT+syvfHVK8Abc=";
    })
  ];

  postPatch = ''
    substituteInPlace Cargo.toml \
      --replace-fail '"pkg-config",' '"pkg-config", "link-dynamic",'
  '';

  env = {
    RUSTFLAGS = "--cfg tracing_unstable";
    LIBSQLITE3_SYS_USE_PKG_CONFIG = "1";
    DEVENV_IS_RELEASE = true;
  };

  cargoBuildFlags = [
    "-p"
    "devenv"
    "-p"
    "devenv-run-tests"
    "-p"
    "devenv-proxy"
  ];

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
    rustCrates.webpki-roots_1
    cmake
    installShellFiles
    makeBinaryWrapper
    pkg-config
    protobuf
    rustPlatform.bindgenHook
  ];

  buildInputs = [
    aws-lc
    openssl
    sqlite
    dbus
    libghostty-vt-0_1
    llvmPackages.clang-unwrapped
    nix_components.nix-expr-c
    nix_components.nix-store-c
    nix_components.nix-util-c
    nix_components.nix-flake-c
    nix_components.nix-cmd-c
    nix_components.nix-fetchers-c
    nix_components.nix-main-c
    zstd
  ];

  nativeCheckInputs = [
    gitMinimal
    bash
  ];

  preCheck = ''
    # Initialize git repo for tests that use git-root-relative imports
    pushd $NIX_BUILD_TOP/source
    git init -b main
    git config user.email "test@example.com"
    git config user.name "Test User"
    git add -A
    popd
  '';

  useNextest = true;
  # Binding a TCP socket is not permitted in the darwin sandbox.
  checkFlags = [
    "--skip"
    "waits_for_previous_proxy_to_release_control_socket"
  ];

  cargoTestFlags = [
    "-p"
    "devenv"
  ];

  postInstall =
    let
      setDefaultLocaleArchive = lib.optionalString (glibcLocalesUtf8 != null) ''
        --set-default LOCALE_ARCHIVE ${glibcLocalesUtf8}/lib/locale/locale-archive
      '';
    in
    ''
      wrapProgram $out/bin/devenv \
        --prefix PATH ":" "$out/bin:${lib.getBin cachix}/bin:${lib.getBin nixd}/bin" \
        ${setDefaultLocaleArchive}

      wrapProgram $out/bin/devenv-run-tests \
        --prefix PATH ":" "$out/bin:${lib.getBin cachix}/bin:${lib.getBin nixd}/bin" \
        ${setDefaultLocaleArchive}

      # Generate manpages
      cargo xtask generate-manpages --out-dir man
      installManPage man/*

      # Generate shell completions (devenv must be in PATH)
      compdir=./completions
      export PATH="$out/bin:$PATH"
      for shell in bash fish zsh; do
        cargo xtask generate-shell-completion $shell --out-dir $compdir
      done

      installShellCompletion --cmd devenv \
        --bash $compdir/devenv.bash \
        --fish $compdir/devenv.fish \
        --zsh $compdir/_devenv
    '';

  passthru.tests = {
    version = testers.testVersion {
      package = devenv;
      command = "export XDG_DATA_HOME=$PWD; devenv version";
    };
  };

  meta = {
    changelog = "https://github.com/cachix/devenv/releases";
    description = "Fast, Declarative, Reproducible, and Composable Developer Environments";
    homepage = "https://github.com/cachix/devenv";
    license = lib.licenses.asl20;
    mainProgram = "devenv";
    maintainers = with lib.maintainers; [
      domenkozar
      sandydoo
      anish
    ];
  };
}
