{
  lib,
  rustPlatform,
  fetchCrate,
  pkg-config,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "cargo-ament-build";
  version = "0.1.11";

  src = fetchCrate {
    inherit (finalAttrs) pname version;
    hash = "sha256-R6Gsq3n83f6IA1HedRilJFXeVsYceNH90PzUN3ylB0g=";
  };

  cargoHash = "sha256-S30DssQ1KnMbhj0BGWVeSs07fN778BbM8EiMrAtNjuY=";

  nativeBuildInputs = [ pkg-config ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Cargo plugin for use with colcon workspaces";
    homepage = "https://github.com/ros2-rust/cargo-ament-build";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ guelakais ];
  };
})
