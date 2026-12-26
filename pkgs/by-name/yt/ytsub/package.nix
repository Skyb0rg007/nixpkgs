{
  lib,
  fetchFromGitHub,
  rustCrates,
  rustPlatform,
  pkg-config,
  aws-lc,
  sqlite,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "ytsub";
  version = "0.11.1";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "sarowish";
    repo = "ytsub";
    tag = "v${finalAttrs.version}";
    hash = "sha256-LhXdR60grbvqnUsQJYWqFy6c+fC7j95/n+oFn5CYOhM=";
  };

  cargoHash = "sha256-5siJSf4NzgyPbGcqziNR6ms5eneeZSt+tvQ/EICMZ8s=";

  postPatch = ''
    # Upstream requires an exact version, but use the one from rustCrates
    substituteInPlace Cargo.toml \
      --replace-fail 'h2 = "=' 'h2 = "'
  '';

  nativeBuildInputs = [
    rustCrates.h2_0_4
    rustCrates.quinn-proto_0_11
    rustCrates.rustls_0_23
    rustCrates.webpki-root-certs_1
    pkg-config
  ];

  buildInputs = [
    aws-lc
    sqlite
  ];

  meta = {
    description = "Subscriptions only TUI Youtube client";
    homepage = "https://github.com/sarowish/ytsub";
    changelog = "https://github.com/sarowish/ytsub/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ sarowish ];
    mainProgram = "ytsub";
  };
})
