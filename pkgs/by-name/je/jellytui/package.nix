{
  lib,
  rustPlatform,
  fetchCrate,
  pkg-config,
  mpv,
  openssl,
  makeWrapper,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "jellytui";
  version = "0.1.5";

  src = fetchCrate {
    inherit (finalAttrs) pname version;
    hash = "sha256-/+wotzDBuD82PEY2sqqOfzGD1tYuEPF3lys++VDOOM4=";
  };

  cargoHash = "sha256-BuXscB+bFm+Q+h+QPNs9rvsdx2MTV/6obxE8CIRks78=";

  nativeBuildInputs = [
    pkg-config
    makeWrapper
  ];

  buildInputs = [
    openssl
    mpv
  ];

  postInstall = ''
    wrapProgram $out/bin/jellytui \
      --prefix PATH : ${lib.makeBinPath [ mpv ]}
  '';

  meta = {
    description = "TUI client for Jellyfin, using mpv";
    homepage = "https://github.com/tyrantlink/jellytui";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ yanek ];
    mainProgram = "jellytui";
  };
})
