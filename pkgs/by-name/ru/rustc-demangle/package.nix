{
  rustPlatform,
  fetchCrate,
  lib,
  stdenv,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "rustc-demangle";
  version = "0.1.28";

  # The C API crate's Cargo.lock pins rustc-demangle, so its version decides
  # which rustc-demangle is built. The git repository has no Cargo.lock.
  src = fetchCrate {
    pname = "rustc-demangle-capi";
    version = "0.1.2";
    hash = "sha256-ACiAnAHT+NDw/3C9laBmPixWvBHLD60FciHjSR3Iifg=";
  };

  cargoHash = "sha256-HfhEmdkJaGoFaPmmLwvQe4beP1ojPNkKD4RxLw4croo=";

  postPatch = ''
    if ! grep -A1 -x 'name = "rustc-demangle"' Cargo.lock | grep -qxF 'version = "${finalAttrs.version}"'; then
      echo "rustc-demangle-capi ${finalAttrs.src.version} does not use rustc-demangle ${finalAttrs.version}" >&2
      exit 1
    fi
  '';

  postInstall = ''
    mkdir -p $out/lib
    cp target/${stdenv.hostPlatform.rust.rustcTargetSpec}/release/librustc_demangle${stdenv.hostPlatform.extensions.sharedLibrary} $out/lib
    cp -R include $out
  '';

  meta = {
    description = "Rust symbol demangling";
    homepage = "https://github.com/rust-lang/rustc-demangle";
    license = with lib.licenses; [
      asl20
      mit
    ];
    platforms = lib.platforms.unix;
    maintainers = with lib.maintainers; [ sledgehammervampire ];
  };
})
