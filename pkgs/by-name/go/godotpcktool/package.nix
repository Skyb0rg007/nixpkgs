{
  lib,
  stdenv,
  fetchFromGitHub,
  nix-update-script,
  cmake,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "godotpcktool";
  version = "2.3";

  src = fetchFromGitHub {
    owner = "hhyyrylainen";
    repo = "GodotPckTool";
    tag = "v${finalAttrs.version}";
    hash = "sha256-v8etiUKVxSgVSB3ARqdLgbp3SEC12xBf0HXDl1RJRug=";
    fetchSubmodules = true;
  };

  # Upstream hardcodes ld.gold for Release builds. Gold is deprecated and being
  # removed from binutils, so use the default linker.
  # https://github.com/NixOS/nixpkgs/issues/450815
  postPatch = ''
    substituteInPlace src/CMakeLists.txt \
      --replace-fail '"-s -fuse-ld=gold"' '"-s"'
  '';

  nativeBuildInputs = [
    cmake
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Standalone tool for extracting and creating Godot .pck files";
    homepage = "https://github.com/hhyyrylainen/GodotPckTool";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ ambossmann ];
    mainProgram = "godotpcktool";
    platforms = lib.platforms.linux;
  };
})
