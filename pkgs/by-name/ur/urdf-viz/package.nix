{
  autoPatchelfHook,
  fetchCrate,
  rustPlatform,
  stdenv,
  libGL,
  libxrandr,
  libxi,
  libxinerama,
  libxcursor,
  libx11,
  lib,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "urdf-viz";
  version = "0.46.1";

  src = fetchCrate {
    inherit (finalAttrs) pname version;
    hash = "sha256-u1pxAEmdRAfRfMLOd9SvaVW/n0wYyVXFTe+a+gW0ouI=";
  };

  cargoHash = "sha256-6ar9T8A2+lW+VIflw/UCoYXBEYXR0JvENQJdL0LQGIU=";

  # Add all buildtime dependencies
  nativeBuildInputs = lib.optionals stdenv.hostPlatform.isLinux [ autoPatchelfHook ];

  # Add all runtime dependencies
  buildInputs = [
    stdenv.cc.cc.lib
    libGL
    libx11
    libxcursor
    libxrandr
    libxinerama
    libxi
  ];

  # Tell autopatchelf about the dependency that is linked through dlopen
  runtimeDependencies = [
    libGL
    libx11
    libxcursor
    libxrandr
    libxinerama
    libxi
  ];

  meta = {
    description = "Visualizer for URDF and XACRO files";
    homepage = "https://github.com/openrr/urdf-viz";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ hrrs01 ];
  };
})
