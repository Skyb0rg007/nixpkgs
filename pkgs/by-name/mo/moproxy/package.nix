{
  fetchFromGitHub,
  rustCrates,
  rustPlatform,
  fetchurl,
  lib,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "moproxy";
  version = "0.5.1";

  src = fetchFromGitHub {
    owner = "sorz";
    repo = "moproxy";
    rev = "v${finalAttrs.version}";
    hash = "sha256-Rqno+cg44IWBJbKWUP6BnxzwCjuNhFo9nBF6u2jlyA4=";
  };

  cargoHash = "sha256-SJHsXck2f9xJZ4GmOkISjdfqxlF4LCAH9WYjqSqFFkE=";

  allowOutdatedCrates = [
    "h2@0.3"
    "rustls@0.21"
    "rustls-webpki@0.101"
    "webpki-roots@0.25"
  ];

  nativeBuildInputs = [ rustCrates.ring_0_17 ];

  preBuild =
    let
      webBundle = fetchurl {
        url = "https://github.com/sorz/moproxy-web/releases/download/v0.1.8/build.zip";
        hash = "sha256-bLC76LnTWR2/xnDcZtX/t0OUmP7vdI/o3TCRzG9eH/g=";
      };
    in
    ''
      # build script try to download from network
      sed -i '15s/.*/let zip_path = PathBuf::from("${
        lib.escape [ "/" ] (toString webBundle)
      }");/' build.rs
    '';

  meta = {
    homepage = "https://github.com/sorz/moproxy";
    description = "Transparent TCP to SOCKSv5/HTTP proxy on Linux written in Rust";
    license = lib.licenses.mit;
    mainProgram = "moproxy";
    maintainers = with lib.maintainers; [ oluceps ];
    platforms = lib.platforms.linux;
  };
})
