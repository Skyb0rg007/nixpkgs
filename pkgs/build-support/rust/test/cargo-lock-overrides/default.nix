{
  fetchCrate,
  runCommand,
  rustPlatform,
}:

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
            hash = "sha256-aI7c1DUPBRgmAb9PYurheIY3S3/ZUI8kY42c5dHMP40=";
          })
          (fetchCrate {
            pname = "libc";
            version = "0.2.95";
            hash = "sha256-zrR59reYvRzzz8m+D2bgnALsbU0bDQ/tuKbr4jFE4Lg=";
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

  # Cargo keeps the line endings of the lockfile
  windowsLineEndings = mkTest "windows-line-endings" {
    src = ../import-cargo-lock/basic/package;
    cargoLock.lockFile = ../import-cargo-lock/basic/package/Cargo.lock;
    postPatch = ''
      sed -i 's/$/\r/' Cargo.lock "$cargoDepsCopy/Cargo.lock"
    '';
  };

  # Cargo only removes the outdated crate, because nothing depends on it. This must not update
  # others, like cfg-if, which has a newer version in the directory.
  unusedCrate = mkTest "unused-crate" {
    src = ../import-cargo-lock/basic/package;
    cargoLock.lockFile = ../import-cargo-lock/basic/package/Cargo.lock;
    cargoLockOverrides = [
      (rustPlatform.importCargoLock {
        lockFileContents = ''
          [[package]]
          name = "cfg-if"
          version = "1.0.1"
          source = "registry+https://github.com/rust-lang/crates.io-index"
          checksum = "9555578bc9e57714c812a1f84e4fc5b4d21fcb063490c624de019f7464c91268"
        '';
      })
      (runCommand "unused-1.0.1" { } ''
        mkdir -p $out/src
        touch $out/src/lib.rs
        printf '[package]\nname = "unused"\nversion = "1.0.1"\n' > $out/Cargo.toml
      '')
    ];
    postPatch = ''
      chmod u+w Cargo.lock "$cargoDepsCopy/Cargo.lock"
      tee -a Cargo.lock >> "$cargoDepsCopy/Cargo.lock" <<'EOF'

      [[package]]
      name = "unused"
      version = "1.0.0"
      source = "registry+https://github.com/rust-lang/crates.io-index"
      EOF
    '';
    preBuild = ''
      grep -A1 'name = "cfg-if"' Cargo.lock | grep -F 'version = "1.0.0"'
      if grep 'name = "unused"' Cargo.lock; then
        exit 1
      fi
    '';
  };

  # Dependencies of other packages keep their version, even if they allow another one that is
  # in the lockfile.
  unrelated = mkTest "unrelated" {
    src = ./package;
    cargoLock.lockFile = ./package/Cargo.lock;
    cargoLockOverrides = [
      (fetchCrate {
        pname = "memoffset";
        version = "0.9.1";
        hash = "sha256-/5eTGh6ascAzNMo+VFCgGja8NNE6zFd/aZuFruMxjA4=";
      })
    ];
    preBuild = ''
      grep -A1 'name = "memoffset"' Cargo.lock | grep -F 'version = "0.9.1"'
      grep -A4 'name = "cargo-lock-overrides-test"' Cargo.lock | grep -F '"autocfg 1.'
    '';
  };
}
