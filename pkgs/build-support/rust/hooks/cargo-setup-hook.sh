# The names and versions of the crates.io packages in a Cargo.lock
lockedCrates() {
    awk -F '"' '
        /^name = / { name = $2 }
        /^version = / { version = $2 }
        $2 == "registry+https://github.com/rust-lang/crates.io-index" { print name, version }
    ' "$1"
}

# The names and versions of the crates in cargoLockOverrides, with the newest version last.
# With --all, this includes the ones that Cargo does not have to use.
overrideCrates() {
    local override overrides=()
    concatTo overrides cargoLockOverrides
    for override in "${overrides[@]}"; do
        if [[ -e $override/Cargo.toml ]]; then
            stripHash "$override"
        elif [[ ${1-} == --all ]]; then
            printf '%s\n' "$override"/*-[0-9]* | sed 's/.*\///'
        fi
    done | sed -E 's/\.tar\.gz$//; s/-([0-9]+\.[0-9]+\.[0-9]+.*)$/ \1/' | sortVersions
}

# Prereleases are older than the release, which sort only does with a tilde.
sortVersions() {
    tr - '~' | sort --version-sort "$@" | tr '~' -
}

# Cargo considers versions with the same result to be compatible: 1 for 1.2.3, 0.2 for 0.2.3
crateSeries() {
    [[ $1 =~ ^(0\.0\.[0-9]+|0\.[0-9]+|[0-9]+) ]]
    echo "${BASH_REMATCH[1]}"
}

isOlderCrate() {
    [[ $1 != "$2" && $(printf '%s\n' "$1" "$2" | sortVersions | head -1) == "$1" ]]
}

# Prints the crates in srcLockfile that are older than the ones from overrideCrates.
outdatedCrates() {
    overrideCrates "$@" | olderCrates
}

# Prints the crates in srcLockfile that are older than the ones from stdin.
olderCrates() {
    local name version new
    local -A newVersions=()
    while read -r name version; do
        newVersions[$name@$(crateSeries "$version")]="$version"
    done
    while read -r name version; do
        new="${newVersions[$name@$(crateSeries "$version")]-}"
        if [[ -n $new ]] && isOlderCrate "$version" "$new"; then
            echo "$name $version -> $new"
        fi
    done < <(lockedCrates "$srcLockfile")
}

# Changes the versions in srcLockfile. The input is the output of olderCrates, and not empty.
setLockedVersions() {
    local l
    l="$(awk '
        NR==FNR {new[$1 " " $2]=$4; next}
        {for (c in new) {
            split(c, old, " ")
            id="name = \"" old[1] "\"\nversion = \"" old[2] "\"\nsource = \"registry+https://github.com/rust-lang/crates.io-index\""
            if (index($0,id)) {
                sub(/\nversion = "[^"]*"/, "\nversion = \"" new[c] "\"")
                sub(/\nchecksum = "[^"]*"/, "")}
            r=c; gsub(/[.+]/, "\\\\&", r)
            gsub("\"" r "( \\(registry[^\"]*)?\"", "\"" old[1] " " new[c] "\"")}
        print}' - RS= ORS='\n\n' "$srcLockfile")"
    printf '%s\n' "$l" > "$srcLockfile"
}

cargoSetupPostUnpackHook() {
    echo "Executing cargoSetupPostUnpackHook"

    eval "${cargoDepsHook-}"

    # Some cargo builds include build hooks that modify their own vendor
    # dependencies. This copies the vendor directory into the build tree and makes
    # it writable. If we're using a tarball, the unpackFile hook already handles
    # this for us automatically.
    if [ -z $cargoVendorDir ]; then
        if [ -z "$cargoDeps" ]; then
            echo "ERROR: Missing cargoDeps"
            exit 1
        fi

        if [ -d "$cargoDeps" ]; then
            local dest=$(stripHash "$cargoDeps")
            cp -Lr --reflink=auto -- "$cargoDeps" "$dest"
            chmod -R +644 -- "$dest"
        else
            unpackFile "$cargoDeps"
        fi
        export cargoDepsCopy="$(realpath "$(stripHash $cargoDeps)")"
    else
        cargoDepsCopy="$(realpath "$(pwd)/$sourceRoot/${cargoRoot:+$cargoRoot/}${cargoVendorDir}")"
    fi

    # Add the crates from cargoLockOverrides to the vendored ones from crates.io.
    local override crate registry="$cargoDepsCopy/source-registry-0" overrides=()
    [[ -d $registry ]] || registry="$cargoDepsCopy" # importCargoLock
    concatTo overrides cargoLockOverrides
    for override in "${overrides[@]}"; do
        if [[ ! -e $override/Cargo.toml ]]; then
            # A directory of crates
            for crate in "$override"/*-[0-9]*; do
                if [[ ! -e $crate/Cargo.toml ]]; then
                    echo "ERROR: $override in cargoLockOverrides is not an unpacked crate"
                    exit 1
                fi
                [[ -e $registry/${crate##*/} ]] || ln -s "$crate" "$registry"
            done
            continue
        fi
        crate="$(stripHash "$override")"
        if [[ ! $crate =~ -[0-9]+\.[0-9]+\.[0-9]+ ]]; then
            echo "ERROR: The name of $override in cargoLockOverrides has to be <crate>-<version>"
            exit 1
        fi
        crate="$registry/${crate%.tar.gz}"
        if [[ ! -e $crate ]]; then
            mkdir "$crate"
            ln -s "$override"/* "$crate"
            echo '{"files":{}}' > "$crate/.cargo-checksum.json"
        fi
    done

    if [ ! -d .cargo ]; then
        mkdir .cargo
    fi

    config="$cargoDepsCopy/.cargo/config.toml"
    if [[ ! -e $config ]]; then
      config=@defaultConfig@
    fi;

    tmp_config=$(mktemp)
    substitute $config $tmp_config \
      --subst-var-by vendor "$cargoDepsCopy"
    cat ${tmp_config} >> .cargo/config.toml

    cat >> .cargo/config.toml <<'EOF'
    @cargoConfig@
EOF

    echo "Finished cargoSetupPostUnpackHook"
}

# After unpacking and applying patches, check that the Cargo.lock matches our
# src package. Note that we do this after the patchPhase, because the
# patchPhase may create the Cargo.lock if upstream has not shipped one.
cargoSetupPostPatchHook() {
    echo "Executing cargoSetupPostPatchHook"

    cargoDepsLockfile="$cargoDepsCopy/Cargo.lock"
    srcLockfile="$(pwd)/${cargoRoot:+$cargoRoot/}Cargo.lock"

    echo "Validating consistency between $srcLockfile and $cargoDepsLockfile"
    if ! @diff@ $srcLockfile $cargoDepsLockfile; then

      # If the diff failed, first double-check that the file exists, so we can
      # give a friendlier error msg.
      if ! [ -e $srcLockfile ]; then
        echo "ERROR: Missing Cargo.lock from src. Expected to find it at: $srcLockfile"
        echo "Hint: You can use the cargoPatches attribute to add a Cargo.lock manually to the build."
        exit 1
      fi

      if ! [ -e $cargoDepsLockfile ]; then
        echo "ERROR: Missing lockfile from cargo vendor. Expected to find it at: $cargoDepsLockfile"
        exit 1
      fi

      echo
      echo "ERROR: cargoHash or cargoSha256 is out of date"
      echo
      echo "Cargo.lock is not the same in $cargoDepsCopy"
      echo
      echo "To fix the issue:"
      echo '1. Set cargoHash/cargoSha256 to an empty string: `cargoHash = "";`'
      echo '2. Build the derivation and wait for it to fail with a hash mismatch'
      echo '3. Copy the "got: sha256-..." value back into the cargoHash field'
      echo '   You should have: cargoHash = "sha256-XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX=";'
      echo

      exit 1
    fi

    if [[ -n $(outdatedCrates) ]]; then
      cargoSetupUpdateLockfile
    fi

    unset cargoDepsCopy

    echo "Finished cargoSetupPostPatchHook"
}

cargoSetupUpdateLockfile() {
    echo "Updating Cargo.lock to use cargoLockOverrides"

    # Files outside of sourceRoot are read-only.
    chmod u+w "$(dirname "$srcLockfile")"
    if [[ -L $srcLockfile ]]; then
        # postPatch may have symlinked it from the store.
        cp --remove-destination --no-preserve=mode "$(realpath "$srcLockfile")" "$srcLockfile"
    else
        chmod u+w "$srcLockfile"
    fi

    # Cargo keeps the old version of a crate or fails if the new one needs newer dependencies.
    # Only then, also update the dependencies that have a newer version in a directory.
    local name version scope packages outdated original updated newer
    original="$(mktemp)"
    updated="$(mktemp)"
    cat "$srcLockfile" > "$original"
    # The package may support older Rust versions than the new crates.
    local -x CARGO_RESOLVER_INCOMPATIBLE_RUST_VERSIONS=allow
    for scope in "" --all; do
        packages=()
        while read -r name version _; do
            packages+=(--package "https://github.com/rust-lang/crates.io-index#$name@$version")
        done < <(outdatedCrates $scope)

        (
            cd "$(dirname "$srcLockfile")" &&
                cargo update --offline "${packages[@]}"
        ) || [[ -z $scope ]]

        outdated="$(outdatedCrates)"
        if [[ -z $outdated ]]; then
            # Cargo unlocks what the updated crates depend on. This can move the dependencies of
            # other packages to another version that is in the lockfile, like 1.0 instead of 2.0.
            # So only take the new versions, and let Cargo add what these need.
            cat "$srcLockfile" > "$updated"
            cat "$original" > "$srcLockfile"
            newer="$(lockedCrates "$updated" | olderCrates)"
            if [[ -z $newer ]] || ! {
                setLockedVersions <<< "$newer"
                (cd "$(dirname "$srcLockfile")" && cargo metadata --offline --format-version=1 > /dev/null)
            } || [[ -n $(outdatedCrates) ]]; then
                echo "Using the Cargo.lock from cargo update, which may have other changes"
                cat "$updated" > "$srcLockfile"
            fi
            return
        fi
    done

    echo "ERROR: Cargo did not update these crates to the version in cargoLockOverrides:"
    echo "$outdated"
    echo "Another crate may require the old version, or the new one needs a crate that is missing."
    exit 1
}

cargoUseSystemLibs() {
  # Sentinel directory that doesn't exist. For packages
  # Where you tell it directories, but can't force it to only
  # use system libraries
  #
  # Note that this isn't perfect, as some have fallbacks if their probing fails.
  local -r sentinel_dir="$(mktemp -du nixpkgs.XXXX)/use/system/library"

  # https://docs.rs/system-deps/8.0.0/system_deps/#internally-build-system-libraries
  export SYSTEM_DEPS_BUILD_INTERNAL="never"

  # https://github.com/aws/aws-lc-rs/blob/741dbf573a64b6a1e1e6b7c1131a0f8153a28441/aws-lc-sys/README.md#automatic-detection
  export AWS_LC_SYS_USE_SYSTEM="1"

  # https://github.com/rust-openssl/rust-openssl/blob/b46d5ec06144795e8f9e118c44bebd392956917a/openssl-sys/build/main.rs#L53
  export OPENSSL_NO_VENDOR="1"

  # 1 = Links statically to the vendored one
  # 0 = Use pkg-config
  # https://github.com/rust-lang/libz-sys/blob/2ce3271849d85329b668e0bac9f21427ecf8aef9/build.rs#L256
  export LIBZ_SYS_STATIC="0"

  # https://github.com/rusqlite/rusqlite/blob/db83b9b08d9cab73f912501eefb8df7b100acd7d/libsqlite3-sys/build.rs#L53
  export LIBSQLITE3_SYS_USE_PKG_CONFIG="1"

  # https://github.com/gyscos/zstd-rs/blob/ad18ca4e275aed9acc3087d7c1c65d03ab67ad6e/zstd-safe/zstd-sys/build.rs#L279
  export ZSTD_SYS_USE_PKG_CONFIG="1"

  # https://github.com/rust-lang/git2-rs/blob/a00922bcdf0f78419aa5dd0d3643e73ce01672a8/libgit2-sys/build.rs#L95
  export LIBGIT2_NO_VENDOR="1"

  # https://github.com/sodiumoxide/sodiumoxide/blob/3057acb1a030ad86ed8892a223d64036ab5e8523/libsodium-sys/build.rs#L34
  export SODIUM_USE_PKG_CONFIG="1"

  # https://github.com/rust-onig/rust-onig/blob/73e63eb3eea6d93d24a4aadf7fea580287750c7d/onig_sys/build.rs#L250
  export RUSTONIG_SYSTEM_LIBONIG="1"

  # https://github.com/rust-lang/ssh2-rs/blob/0a11bdd4eecf4525e540c30f14b15ab1c07194b7/libssh2-sys/build.rs#L23
  export LIBSSH2_SYS_USE_PKG_CONFIG="1"

  # We can only supply the src dir.
  # https://github.com/nginx/ngx-rust/tree/main/nginx-sys#input-variables
  # Since we don't want to pull it in for every build, we set it to a dummy value
  # in all builds, but lets the user set it via `env.NGINX_SOURCE_DIR = nginx.src`
  export NGINX_SOURCE_DIR="${NGINX_SOURCE_DIR:-"$sentinel_dir/nginx/src"}"

  # We can only supply the lib and include dirs
  # https://github.com/duckdb/duckdb-rs/blob/ea700a79534c8e8c22a9ac685135f15c31de91d3/crates/libduckdb-sys/build.rs#L203
  # Set to sentinel by default again
  # There is also a DUCKDB_LIB_DIR var, but I think only one needs to be set.
  export DUCKDB_DOWNLOAD_LIB="0"
  export DUCKDB_INCLUDE_DIR="${DUCKDB_INCLUDE_DIR:-"$sentinel_dir/duckdb/include"}"

  # https://github.com/tikv/jemallocator/blob/a181911517adff5331e43dfd9804086f7c392a25/jemalloc-sys/build.rs#L132
  export JEMALLOC_OVERRIDE="${JEMALLOC_OVERRIDE:-"$sentinel_dir/lib/libjemalloc"}"
}

# Cargo defaults to one job per host CPU. Limit builds that invoke Cargo
# directly (e.g. through Meson or Make) to NIX_BUILD_CORES, like cargoBuildHook.
# This runs in a phase because stdenv normalizes NIX_BUILD_CORES after
# sourcing setup hooks.
cargoSetupBuildJobs() {
  export CARGO_BUILD_JOBS="${CARGO_BUILD_JOBS:-$NIX_BUILD_CORES}"
}

postUnpackHooks+=(cargoSetupBuildJobs)

if [[ -z "${dontCargoUseSystemLibs-}" ]]; then
  preConfigureHooks+=(cargoUseSystemLibs)
fi

if [ -z "${dontCargoSetupPostUnpack-}" ]; then
  postUnpackHooks+=(cargoSetupPostUnpackHook)
fi

if [ -z ${cargoVendorDir-} ]; then
  postPatchHooks+=(cargoSetupPostPatchHook)
fi
