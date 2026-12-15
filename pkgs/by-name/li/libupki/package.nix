{
  lib,
  stdenv,
  pkgs,
  fetchFromGitHub,
  makeSetupHook,
  newScope,
  rust,
  testers,
  validatePkgConfig,
  writeScript,
  zlib,
}:

# OpenSSL links against this library, while Cargo and (through Python and
# CMake) rustc both depend on OpenSSL. To keep that from becoming a cycle, this
# is built
#
# - without Cargo, by using crate2nix and buildRustCrate, and
# - with upstream's rustc binaries, like those that bootstrap nixpkgs' own
#   rustc but pinned separately, patched without using anything that depends
#   on OpenSSL.
#
# Cargo.nix only covers what is needed for the C library, see update.sh.

let
  # OpenSSL only uses this on Linux. When cross compiling there is no cycle to
  # break, since the OpenSSL that rustc depends on is the one from buildPackages
  # (and the binaries only include the standard library for their own platform).
  useBootstrapRust =
    stdenv.hostPlatform.isLinux && lib.systems.equals stdenv.buildPlatform stdenv.hostPlatform;

  # autoPatchelfHook depends on Python, and thus on OpenSSL. rustc only needs
  # very little of what it does.
  patchRustcHook =
    makeSetupHook
      {
        name = "patch-rustc-hook";
        substitutions.rpath = lib.makeLibraryPath [
          stdenv.cc.cc
          zlib
        ];
      }
      (
        writeScript "patch-rustc-hook.sh" ''
          patchRustc() {
            local file
            while IFS= read -r -d "" file; do
              isELF "$file" || continue
              patchelf --add-rpath "@rpath@" "$file"
              if patchelf --print-interpreter "$file" &> /dev/null; then
                patchelf --set-interpreter "$(< "$NIX_BINTOOLS/nix-support/dynamic-linker")" "$file"
              fi
            done < <(find "$out/bin" "$out/lib" "$out/libexec" -type f \( -perm -0100 -o -name "*.so*" \) -print0)
          }
          postFixupHooks+=(patchRustc)
        ''
      );

  # The rustc binaries are pinned here rather than taken from rustc's own
  # bootstrap, because a change to libupki rebuilds OpenSSL and so most of
  # nixpkgs. Update them only when upki needs a newer Rust (its rust-version).
  # Hashes come from pkgs/development/compilers/rust/print-hashes.sh.
  bootstrapVersion = "1.100.1";
  bootstrapHashes = {
    i686-unknown-linux-gnu = "1b27023e907f08ffb6730f2628141afd433322dd53c52f2f2fddfc5681f04e4f";
    x86_64-unknown-linux-gnu = "0b9af2dbe8d25733adcaac2da452fbe3e43cf4300255102d20d4d1c2e386935d";
    x86_64-unknown-linux-musl = "6eaa7d05e600627ee1e8aadb219cd5ce05340a20ad2b94ebf0b2a8f6a92e6090";
    arm-unknown-linux-gnueabihf = "ea548e10c11b5086b65f496c8875d2b29fb6265b3ce468be5c3cd2c7f56f852a";
    armv7-unknown-linux-gnueabihf = "52c9e9c91d055f386cff27fb86880d0954afbc8144d1ab051207dadfbd8b875c";
    aarch64-unknown-linux-gnu = "f86f656ac30e656a306e3af48b8333fe9e9616454301714358c05a91dfd2754e";
    aarch64-unknown-linux-musl = "7eb70befcbc1d16043f2739980fd11e7f374283f3040e151bbfdb7d8e3ce1091";
    powerpc64-unknown-linux-gnu = "29ea8eb1cee305262972d43bd9b1b5a7220e9ae118a49fad9c07a60d9af7fa2f";
    powerpc64le-unknown-linux-gnu = "3622e07b266351bb7116146d5939473d2cddb04dbc25c25a63798cf841df9139";
    powerpc64le-unknown-linux-musl = "945c8585c405d2d0d1b4c75bdb8724a3fd8db00dfe1a6edfd7965d4d81f68171";
    riscv64gc-unknown-linux-gnu = "2cd24bfa2d1c5b7f608576131c343bcffa7abce1831d8ce426076501f3df62f1";
    s390x-unknown-linux-gnu = "0c2ac944ff8522eb14dd80cd63432d59d38b8227b8879315dd35d9882b685549";
    loongarch64-unknown-linux-gnu = "65905768192e74d8713e3e600a6899e904a4e76b5a5065f8239480e32672fb46";
    loongarch64-unknown-linux-musl = "7c8e0099347440275fe5ef290212be8815cfaaf706379bbd1aba0ca4e1323215";
  };

  bootstrapRust = rust.packages.prebuilt.override {
    version = bootstrapVersion;
    hashes = bootstrapHashes;
    callPackage = newScope {
      autoPatchelfHook = patchRustcHook;
      # In buildPackages, the default gcc is the cross compiler.
      gcc = stdenv.cc;
    };
  };

  cargoNix = import ./Cargo.nix {
    inherit pkgs;
    rootFeatures = [ "capi" ];
    buildRustCrateForPkgs =
      pkgs: crate:
      pkgs.buildRustCrate.override
        (
          {
            cargo = null;
            defaultCrateOverrides = { };
          }
          // lib.optionalAttrs useBootstrapRust { inherit (bootstrapRust) rustc; }
        )
        (
          crate
          //
            lib.optionalAttrs
              (useBootstrapRust && stdenv.hostPlatform.rust.rustcTarget == "x86_64-unknown-linux-gnu")
              {
                # Upstream defaults to lld on x86_64-unknown-linux-gnu, we want to use our linker
                env.NIX_RUSTFLAGS = "-Clinker-features=-lld -Clink-self-contained=-linker";
              }
          // lib.optionalAttrs (crate.crateName == "upki") {
            inherit src;
            workspace_member = "upki";
            type = [ "cdylib" ];
            extraRustcOpts = crate.extraRustcOpts ++ map (arg: "-C link-arg=-Wl,${arg}") linkerArgs;
          }
        );
  };

  inherit (cargoNix.internal.crates.upki) version;

  # libupki only needs libgcc_s from GCC, which has an output of its own that
  # is much smaller than the one with all of GCC's libraries. This library ends
  # up in the closure of nearly everything, through OpenSSL.
  gccLib = lib.getLib stdenv.cc.cc;
  useLibgcc = stdenv.hostPlatform.isElf && stdenv.cc.isGNU && stdenv.cc.cc ? libgcc;

  src = fetchFromGitHub {
    owner = "rustls";
    repo = "upki";
    tag = "v${version}";
    hash = "sha256-oelZMUw3dTAoPSf7kIXpQy5/BOb3DP20CCKb7+HCu0g=";
  };

  # Same file names and ABI versioning as cargo-c.
  soVersion = lib.versions.major version;
  inherit (stdenv.hostPlatform.extensions) sharedLibrary;
  libraryName =
    v: if stdenv.hostPlatform.isDarwin then "libupki.${v}.dylib" else "libupki${sharedLibrary}.${v}";
  linkerArgs =
    if stdenv.hostPlatform.isDarwin then
      [
        "-install_name,$out/lib/${libraryName soVersion}"
        "-current_version,${version}"
        "-compatibility_version,${soVersion}"
      ]
    else
      [ "-soname,${libraryName soVersion}" ];
in

cargoNix.rootCrate.build.overrideAttrs (
  finalAttrs: prevAttrs: {
    pname = "libupki";
    name = "${finalAttrs.pname}-${version}";

    outputs = [
      "out"
      "dev"
    ];
    outputDev = "dev";

    strictDeps = true;
    __structuredAttrs = true;

    installPhase = ''
      runHook preInstall

      install -Dm755 target/lib/libupki-*${sharedLibrary} $out/lib/${libraryName version}
      ln -s ${libraryName version} $out/lib/${libraryName soVersion}
      ln -s ${libraryName version} $out/lib/libupki${sharedLibrary}

      install -Dm644 upki.h -t $dev/include/upki

      mkdir -p $dev/lib/pkgconfig
      cat > $dev/lib/pkgconfig/upki.pc <<EOF
      prefix=$out
      libdir=$out/lib
      includedir=$dev/include

      Name: upki
      Description: ${finalAttrs.meta.description}
      Version: ${version}
      Libs: -L\''${libdir} -lupki
      Cflags: -I\''${includedir}/upki
      EOF

      runHook postInstall
    '';

    postFixup = lib.optionalString useLibgcc ''
      lib=$out/lib/${libraryName version}
      patchelf --set-rpath "$(patchelf --print-rpath "$lib" | sed 's|${gccLib}/lib|${stdenv.cc.cc.libgcc}/lib|g')" "$lib"
    '';

    nativeInstallCheckInputs = [ validatePkgConfig ];
    doInstallCheck = true;

    disallowedReferences =
      # libstd comes from the bootstrap binaries, but nothing else should.
      lib.optionals useBootstrapRust [
        bootstrapRust.rustc
        bootstrapRust.rustc-unwrapped
      ]
      ++ lib.optional useLibgcc gccLib;

    passthru = {
      inherit src;
      updateScript = ./update.sh;
      tests.pkg-config = testers.testMetaPkgConfig finalAttrs.finalPackage;
    };

    meta = {
      description = "C library for checking certificate revocation using upki";
      homepage = "https://github.com/rustls/upki";
      changelog = "https://github.com/rustls/upki/releases/tag/${src.tag}";
      license = lib.licenses.OR [
        lib.licenses.mit
        lib.licenses.asl20
      ];
      sourceProvenance = [
        lib.sourceTypes.fromSource
      ]
      # The standard library is statically linked
      ++ lib.optional useBootstrapRust lib.sourceTypes.binaryNativeCode;
      maintainers = [
        lib.maintainers.skyesoss
        lib.maintainers.cpu
      ];
      pkgConfigModules = [ "upki" ];
      platforms = lib.platforms.linux ++ lib.platforms.darwin;
      # There needs to be a rustc binary to bootstrap from, and cdylibs need
      # dynamic linking.
      broken =
        stdenv.hostPlatform.isStatic
        || (useBootstrapRust && !(bootstrapHashes ? ${stdenv.hostPlatform.rust.rustcTarget}));
    };
  }
)
