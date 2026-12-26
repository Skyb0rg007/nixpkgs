{
  lib,
  fetchFromGitHub,
  rustCrates,
  rustPlatform,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "pkarr";
  version = "6.0.0";

  src = fetchFromGitHub {
    owner = "pubky";
    repo = "pkarr";
    rev = "v${finalAttrs.version}";
    hash = "sha256-KVTFBGLcwE+w2WRYkHhq0oOVDXJwVflXIHS9HWGM9AQ=";
  };

  cargoHash = "sha256-0x9H1iEmFa7fNL4+guqnpPJieyrOkRFrlrU0M7EOqqI=";

  nativeBuildInputs = [
    rustCrates.h2_0_4
    rustCrates.quinn-proto_0_11
    rustCrates.rustls_0_23
    rustCrates.webpki-root-certs_1
  ];

  meta = {
    description = "Public Key Addressable Resource Records (sovereign TLDs) ";
    homepage = "https://github.com/pubky/pkarr";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ dpc ];
    mainProgram = "pkarr-server";
  };
})
