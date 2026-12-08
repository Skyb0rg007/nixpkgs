{
  lib,
  stdenv,
  fetchCrate,
  rustPlatform,
  pkg-config,
  bash,
  ronn,
  systemd,
  kmod,
  nixosTests,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "zram-generator";
  version = "1.2.1";

  src = fetchCrate {
    inherit (finalAttrs) pname version;
    hash = "sha256-T2F+pj9N4qMj3U4D23uuleWfZp/6wGYB9vfW6VJbkhc=";
  };

  # The git repository has no Cargo.lock, but the published crate does.
  # https://github.com/systemd/zram-generator/issues/65
  cargoHash = "sha256-jL25c+KKDiu61xQXr9kPsn0cKuYOpUL30rvGVoCSVVs=";

  postPatch = ''
    substituteInPlace Makefile \
      --replace-fail 'target/$(BUILDTYPE)' 'target/${stdenv.hostPlatform.rust.rustcTargetSpec}/$(BUILDTYPE)'
    substituteInPlace src/generator.rs \
      --replace-fail 'Command::new("systemd-detect-virt")' 'Command::new("${systemd}/bin/systemd-detect-virt")' \
      --replace-fail 'Command::new("modprobe")' 'Command::new("${kmod}/bin/modprobe")'
    substituteInPlace src/config.rs \
      --replace-fail 'Command::new("/bin/sh")' 'Command::new("${bash}/bin/sh")'
  '';

  nativeBuildInputs = [
    pkg-config
    ronn
  ];

  buildInputs = [
    systemd
  ];

  preBuild = ''
    # embedded into the binary at build time
    # https://github.com/systemd/zram-generator/blob/v1.2.0/Makefile#LL11-L11C56
    export SYSTEMD_UTIL_DIR=$($PKG_CONFIG --variable=systemdutildir systemd)
  '';

  # error[E0432]: unresolved import `self::consts`
  doCheck = !stdenv.hostPlatform.isLoongArch64;

  dontCargoInstall = true;

  installFlags = [
    "-o program" # already built by cargoBuildHook
    "PREFIX=$(out)"
    "SYSTEMD_SYSTEM_UNIT_DIR=$(out)/lib/systemd/system"
    "SYSTEMD_SYSTEM_GENERATOR_DIR=$(out)/lib/systemd/system-generators"
  ];

  passthru = {
    tests = {
      inherit (nixosTests) zram-generator;
    };
    updateScript = nix-update-script { };
  };

  meta = {
    homepage = "https://github.com/systemd/zram-generator";
    license = lib.licenses.mit;
    description = "Systemd unit generator for zram devices";
    maintainers = with lib.maintainers; [ nickcao ];
  };
})
