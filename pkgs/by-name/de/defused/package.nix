{
  lib,
  fetchFromGitHub,
  meson,
  ninja,
  pkg-config,
  libseccomp,
  libcap,
  linuxHeaders,
  stdenv,
  versionCheckHook,
  nix-update-script,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "defused";
  version = "0.2";
  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "Skyb0rg007";
    repo = "defused";
    tag = "v${finalAttrs.version}";
    hash = "sha256-a1+U+zRd1Kg9Eq+p5uZVOlViCpZ3SpWAMWGar1WcTb0=";
  };

  nativeBuildInputs = [
    meson
    ninja
    pkg-config
  ];

  buildInputs = [
    libcap
    libseccomp
    linuxHeaders
  ];

  doCheck = true;
  dontAddTimeoutMultiplier = true;

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "SETUID-less fusermount3 implementation";
    homepage = "https://github.com/Skyb0rg007/defused/";
    license = lib.licenses.gpl2Only;
    platforms = lib.platforms.linux;
    maintainers = [ lib.maintainers.skyesoss ];
    mainProgram = "fusermount3";
  };
})
