{
  lib,
  rustCrates,
  rustPlatform,
  fetchFromGitHub,
}:
rustPlatform.buildRustPackage (oldAttrs: {
  pname = "yggdrasil-ng";
  version = "0.3.3";

  src = fetchFromGitHub {
    owner = "Revertron";
    repo = "Yggdrasil-ng";
    tag = "v${oldAttrs.version}";
    hash = "sha256-F41lJeFzy4c4ZrDFK7Z8VvK2fPv9CRYSRTi/6sl/GPw=";
  };

  cargoHash = "sha256-4kNWYPqDUtq/XNzd6CbFmgbD76XPU8NTig9sBPvj5Lw=";

  nativeBuildInputs = [
    rustCrates.quinn-proto_0_11
    rustCrates.rustls_0_23
  ];

  __structuredAttrs = true;

  meta = {
    mainProgram = "telemt";
    description = "Yggdrasil Network rewritten in Rust";
    homepage = "https://github.com/Revertron/Yggdrasil-ng";
    license = lib.licenses.mpl20;
    maintainers = with lib.maintainers; [
      r4v3n6101
      malik
    ];
  };
})
