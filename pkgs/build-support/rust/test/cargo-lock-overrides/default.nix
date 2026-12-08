{ fetchCrate, rustPlatform }:

# Build like this from nixpkgs root:
# $ nix-build -A tests.cargoLockOverrides
let
  mkTest =
    name: args:
    rustPlatform.buildRustPackage (
      {
        pname = "cargo-lock-overrides-${name}";
        version = "0.1.0";

        # The lockfiles have cfg-if 1.0.0 and libc 0.2.94
        cargoLockOverrides = [
          (fetchCrate {
            pname = "cfg-if";
            version = "1.0.1";
            unpack = false;
            hash = "sha256-lVVXi8nldxTIEqH4Tk/FtNIfywY0kMYk3gGfdGTJEmg=";
          })
          (fetchCrate {
            pname = "libc";
            version = "0.2.95";
            unpack = false;
            hash = "sha256-eJ2m2T8bhm/+F1r8UyKk12wDhgWhwzGbtXsGlnypijY=";
          })
        ];

        preBuild = ''
          grep -A1 'name = "cfg-if"' Cargo.lock | grep -F 'version = "1.0.1"'
          grep -A1 'name = "libc"' Cargo.lock | grep -F 'version = "0.2.95"'
        '';
      }
      // args
    );
in
{
  # Vendored with fetchCargoVendor
  cargoHash = mkTest "cargo-hash" {
    src = ../import-cargo-lock/basic/package;
    cargoHash = "sha256-3qPeLBzFyaYTBkcwvRQwDtXQTGfvm4FP+us/aRUFiek=";
  };

  # Vendored with importCargoLock, with git dependencies
  cargoLock = mkTest "cargo-lock" {
    src = ../import-cargo-lock/git-dependency/package;
    cargoLock = {
      lockFile = ../import-cargo-lock/git-dependency/package/Cargo.lock;
      outputHashes = {
        "rand-0.8.3" = "0ya2hia3cn31qa8894s3av2s8j5bjwb6yq92k0jsnlx7jid0jwqa";
      };
    };
  };
}
