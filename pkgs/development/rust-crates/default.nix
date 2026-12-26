# Setup hooks that replace vendored Rust crates with the version from ./Cargo.lock:
#
#   nativeBuildInputs = [ rustCrates.rustls_0_23 ];
#
# There is one for every dependency in ./Cargo.toml, named after the versions that Cargo
# considers to be compatible. It also replaces the other ones from there that it depends on.
# An update only rebuilds the packages that use the hook, but all of them fail to build if
# they vendor one of the crates without using its hook.
# checkHook is for packages where all of these crates are too old to be replaced.
{
  lib,
  makeSetupHook,
  pkg-config,
  pkgsTargetTarget,
  rustPlatform,
  stdenv,
}:

let
  manifest = lib.importTOML ./Cargo.toml;
  names = lib.unique (
    lib.mapAttrsToList (name: dependency: dependency.package or name) manifest.dependencies
  );
  packages = (lib.importTOML ./Cargo.lock).package;

  # Dependencies are "name", or "name version" if there are multiple versions
  find =
    dependency: lib.filter (p: dependency == p.name || dependency == "${p.name} ${p.version}") packages;

  # Like crateSeries in cargoSetupHook: 1 for 1.2.3, 0.2 for 0.2.3
  series = version: lib.head (lib.match "(0\\.0\\.[0-9]+|0\\.[0-9]+|[0-9]+).*" version);

  closure =
    package:
    map (node: node.package) (
      lib.genericClosure {
        startSet = map toNode (
          [ package ] ++ lib.concatMap find (lib.attrNames manifest.build-dependencies)
        );
        operator = node: map toNode (lib.concatMap find (node.package.dependencies or [ ]));
      }
    );
  toNode = package: {
    key = "${package.name} ${package.version}";
    inherit package;
  };

  attrName =
    package: "${package.name}_${lib.replaceStrings [ "." ] [ "_" ] (series package.version)}";

  # This only has the names. With the versions, all packages would be rebuilt for a new one.
  setupHook = makeSetupHook {
    name = "rust-crates-check-hook";
    substitutions.names = toString names;
    meta.license = lib.licenses.mit;
  } ./setup-hook.sh;

  mkHook =
    package:
    let
      crate = "${package.name}@${series package.version}";
      crates = closure package;
      usesAwsLc = lib.any (p: p.name == "aws-lc-sys") crates;
      directory = rustPlatform.importCargoLock {
        lockFileContents = lib.concatMapStrings (p: ''
          [[package]]
          name = "${p.name}"
          version = "${p.version}"
          source = "${p.source}"
          checksum = "${p.checksum}"
        '') crates;
      };
    in
    makeSetupHook {
      name = "rust-crate-${attrName package}";
      # cargoSetupHook makes aws-lc-sys use the system library. Older versions that this
      # replaces ignored that, so packages may not have these yet.
      propagatedBuildInputs = [ setupHook ] ++ lib.optional usesAwsLc pkg-config;
      # Where it is not available, rustls has to use ring.
      depsTargetTargetPropagated = lib.optional (
        usesAwsLc && lib.meta.availableOn stdenv.targetPlatform pkgsTargetTarget.aws-lc
      ) pkgsTargetTarget.aws-lc;
      substitutions = {
        inherit crate;
        # The crates that have a hook always replace older ones. Their dependencies are in the
        # directory, and Cargo only uses these if it has to update one of the crates.
        overrides = toString (
          [ directory ]
          ++ map (p: "${directory}/${p.name}-${p.version}") (lib.filter (p: lib.elem p.name names) crates)
        );
      };
      passthru = {
        inherit (package) version;
        updateScript = [
          ./update.sh
          crate
        ];
      };
      meta.license = lib.licenses.mit;
    } ./crate-hook.sh;
in
lib.recurseIntoAttrs (
  lib.listToAttrs (
    map (package: lib.nameValuePair (attrName package) (mkHook package)) (
      lib.filter (package: lib.elem package.name names) packages
    )
  )
  // {
    checkHook = setupHook;
  }
)
