{
  lib,
  stdenv,
  fetchFromGitHub,
  rustPlatform,
  callPackage,
  llvmPackages_23,
  makeBinaryWrapper,
  pkg-config,
  versionCheckHook,
  nix-update-script,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "bald-unwrapped";
  version = "1.0.1-unstable-2026-12-07";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "kevinheavey";
    repo = "bald";
    rev = "46c1c5d8060b936c4e72480747683021a64b27a2";
    hash = "sha256-5eUgBQXb2ImUOvCoXnbP6a9Cz3oiL8X0xgpjydbzzEY=";
  };

  patches = [
    # Find GCC's LTO plugin where GCC installs it (libexec), not only where
    # Debian also links it (lib/gcc).
    # TODO: replace with the upstream commit once merged.
    ./gcc-lto-plugin-prog-name.patch
    # Read LLVM 23's version 11 raw profiles for --irpgo-profile.
    ./temporal-profile-raw-v11.patch
  ];

  cargoHash = "sha256-g7xhNHTx3NOPaGDXvmNMpK2DxGM33eUGHoO4lNH8TRE=";

  env.LLVM_CONFIG = lib.getExe' llvmPackages_23.libllvm.dev "llvm-config";

  # nativeBuildInputs = [
  #   pkg-config
  # ];
  #
  # buildInputs = [
  #   llvmPackages_23.libllvm
  # ];

  # The repository is a workspace of ~1300 internal crates with no
  # default-members, so a bare `cargo build` builds all of them. Only build the
  # linker itself, as upstream's CI and README do.
  cargoBuildFlags = [
    "-p"
    "bald"
    "-p"
    "bald-lto-build"
  ];
  cargoTestFlags = [
    "-p"
    "bald"
  ];

  # The integration suite (~130 test binaries, ~7000 tests) takes hours and
  # wants cross toolchains, qemu and wine; it lives in passthru.tests instead.
  doCheck = false;

  nativeBuildInputs = lib.optionals stdenv.hostPlatform.isLinux [ makeBinaryWrapper ];

  # Install the LTO helper (libbald-lto-<LLVM major>.so) beside bald, which
  # looks for it there. Otherwise bald unpacks the copy embedded in it into
  # ~/.cache, and fails Mach-O, PE and WebAssembly LTO links where that isn't
  # writable, as in Nix builds.
  postInstall = ''
    $out/bin/bald-lto-build --llvm-config "$LLVM_CONFIG" --cxx "$CXX" --install-dir $out/bin
  ''
  # ELF LTO loads LLVM's gold plugin, which bald can't find in nixpkgs by
  # itself. bald picks its flavor from argv[0], so keep that; a user's own
  # BALD_LLVM_PLUGIN still wins.
  + lib.optionalString stdenv.hostPlatform.isLinux ''
    wrapProgram $out/bin/bald --inherit-argv0 \
      --set-default BALD_LLVM_PLUGIN ${lib.getLib llvmPackages_23.libllvm}/lib/LLVMgold.so
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];
  preVersionCheck = ''
    version=${builtins.head (lib.splitString "-" finalAttrs.version)}
  '';

  passthru = {
    updateScript = nix-update-script { extraArgs = [ "--version=branch" ]; };
    tests = callPackage ./tests.nix { } // {
      cargo = callPackage ./cargo-tests.nix { bald-unwrapped = finalAttrs.finalPackage; };
    };
  };

  meta = {
    description = "Fast linker for ELF, Mach-O, PE/COFF, and WebAssembly";
    homepage = "https://github.com/kevinheavey/bald";
    license = lib.licenses.mit;
    platforms = lib.platforms.unix;
    mainProgram = "bald";
    maintainers = [ lib.maintainers.skyesoss ];
  };
})
