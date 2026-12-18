{
  lib,
  rustPlatform,
  fetchFromGitLab,
  pkg-config,
  aws-lc,
  capnproto,
  openssl,
  sqlite,
  zlib,
  nix-update-script,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "sequoia-octopus-librnp";
  version = "1.12.0";
  __structuredAttrs = true;

  src = fetchFromGitLab {
    owner = "sequoia-pgp";
    repo = "sequoia-octopus-librnp";
    tag = "v${finalAttrs.version}";
    hash = "sha256-hjqfpvypyN/cgo/M8XV1n70FcnzEZgJ6DhsucH4VZTU=";
  };

  patches = [
    # Thunderbird 162 refuses to load librnp without rnp_key_get_version
    ./rnp_key_get_version.patch
    # Thunderbird 162 creates new profiles in ~/.config/thunderbird
    ./xdg-profile-dir.patch
  ];

  cargoHash = "sha256-2ACb7v4fxRq0CTsOVV7Zj9FO7xflgtR6CM2O8vJBUE4=";

  nativeBuildInputs = [
    rustPlatform.bindgenHook
    pkg-config
    capnproto
  ];

  buildInputs = [
    aws-lc
    openssl
    sqlite
    # private dependency of the static sqlite
    zlib
  ];

  # Thunderbird already has its own SQLite (libmozsqlite3.so) loaded, which
  # exports most but not all sqlite3_* symbols. With a dynamically linked
  # SQLite, calls would be split between the two copies and crash.
  # Linking statically keeps the symbols private to this library.
  env.SQLITE3_STATIC = "1";

  buildNoDefaultFeatures = true;
  buildFeatures = [
    "crypto-openssl"
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Sequoia-based OpenPGP Backend for Thunderbird";
    homepage = "https://gitlab.com/sequoia-pgp/sequoia-octopus-librnp";
    license = lib.licenses.lgpl2Plus;
    maintainers = [ lib.maintainers.skyesoss ];
  };
})
