{
  rustCrates,
  rustPlatform,
  stdenv,
  testers,
  writeTextDir,
}:

# Build like this from nixpkgs root:
# $ nix-build -A tests.rustCrates
let
  hook = rustCrates.h2_0_4;
  # Prereleases are older than every version that nixpkgs could have.
  old = "0.4.0-alpha";

  # Only runs the check. Cargo.lock is not updated, because this uses cargoVendorDir.
  mkCheck =
    name:
    {
      version,
      hooks,
      allowOutdatedCrates ? [ ],
      cargoSetupHook ? rustPlatform.cargoSetupHook,
    }:
    stdenv.mkDerivation {
      name = "rust-crates-${name}";
      src = writeTextDir "Cargo.lock" ''
        [[package]]
        name = "h2"
        version = "${version}"
        source = "registry+https://github.com/rust-lang/crates.io-index"
      '';
      cargoVendorDir = "vendor";
      postUnpack = "mkdir $sourceRoot/vendor";
      nativeBuildInputs = [ cargoSetupHook ] ++ hooks;
      inherit allowOutdatedCrates;
      installPhase = "touch $out";
      __structuredAttrs = true;
    };

  mkFailure =
    name: message: args:
    testers.testBuildFailure' {
      drv = mkCheck name args;
      expectedBuilderLogEntries = [ message ];
    };
in
{
  # A package with an old lockfile is built with the versions from nixpkgs.
  update = rustPlatform.buildRustPackage {
    pname = "rust-crates-update";
    version = "0.1.0";
    src = ./package;
    cargoLock.lockFile = ./package/Cargo.lock;
    nativeBuildInputs = [ rustCrates.webpki-roots_1 ];
    preBuild = ''
      grep -A1 'name = "webpki-roots"' Cargo.lock \
        | grep -F 'version = "${rustCrates.webpki-roots_1.version}"'
    '';
  };

  allowed = mkCheck "allowed" {
    version = "0.1.0";
    hooks = [ rustCrates.checkHook ];
    allowOutdatedCrates = [ "h2@0.1" ];
  };

  missingHook = mkFailure "missing-hook" "rustCrates.h2_0_4 (h2@0.4)" {
    version = old;
    hooks = [ rustCrates.checkHook ];
  };

  notUpdated = mkFailure "not-updated" "ERROR: h2 ${old} was not updated to ${hook.version}" {
    version = old;
    hooks = [ hook ];
  };

  # The hook for one version does not allow others.
  outdated = mkFailure "outdated" "rustCrates.h2_0_1 (h2@0.1)" {
    version = "0.1.0";
    hooks = [ hook ];
  };

  noLongerOutdated =
    mkFailure "no-longer-outdated" ''ERROR: Remove "h2@0.1" from allowOutdatedCrates.''
      {
        inherit (hook) version;
        hooks = [ hook ];
        allowOutdatedCrates = [ "h2@0.1" ];
      };

  missingCargoSetupHook =
    mkFailure "missing-cargo-setup-hook" "ERROR: rustCrates needs rustPlatform.cargoSetupHook"
      {
        inherit (hook) version;
        hooks = [ hook ];
        cargoSetupHook = null;
      };
}
