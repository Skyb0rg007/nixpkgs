# Makes sure that a package uses the hooks from rustCrates for all crates that have one.

# This has to run after cargoSetupHook updated Cargo.lock, so add it as the last hook.
checkNixpkgsCratesPrePatch() {
    postPatchHooks+=(checkNixpkgsCrates)
}
prePatchHooks+=(checkNixpkgsCratesPrePatch)

checkNixpkgsCrates() {
    if ! declare -F cargoSetupPostPatchHook > /dev/null; then
        echo "ERROR: rustCrates needs rustPlatform.cargoSetupHook in nativeBuildInputs"
        exit 1
    fi

    # All crates that have a hook. This does not have the versions, because then every package
    # would be rebuilt when nixpkgs gets a new one.
    local names=" @names@ "

    local name version spec locked failed=
    local -A available=() used=()
    local -a allowed=() missing=()
    concatTo allowed allowOutdatedCrates

    while read -r name version; do
        available[$name@$(crateSeries "$version")]="$version"
    done < <(overrideCrates)

    locked="$(lockedCrates "${cargoRoot:+$cargoRoot/}Cargo.lock")"
    while read -r name version; do
        spec="$name@$(crateSeries "$version")"
        if [[ $names != *" $name "* ]]; then
            continue
        fi
        used[$spec]=1
        if [[ -n ${available[$spec]-} ]]; then
            if isOlderCrate "$version" "${available[$spec]}"; then
                echo "ERROR: $name $version was not updated to ${available[$spec]}"
                failed=1
            fi
        elif [[ " ${allowed[*]} " != *" $spec "* ]]; then
            missing+=("$spec")
        fi
    done <<< "$locked"

    if (( ${#missing[@]} > 0 )); then
        echo "ERROR: Add this to nativeBuildInputs, to use the versions from nixpkgs:"
        for spec in "${missing[@]}"; do
            echo "rustCrates.${spec//[@.]/_} ($spec)"
        done
        echo "If one does not exist, update the dependencies of this package if possible."
        echo "Otherwise, add it to allowOutdatedCrates, like \"${missing[0]}\"."
        failed=1
    fi

    for spec in "${allowed[@]}"; do
        if [[ -z ${used[$spec]-} || -n ${available[$spec]-} ]]; then
            echo "ERROR: Remove \"$spec\" from allowOutdatedCrates. It is updated by a hook, or not used anymore."
            failed=1
        fi
    done

    for spec in "${nixpkgsCrates[@]}"; do
        if [[ -z ${used[$spec]-} ]]; then
            echo "Warning: This package does not need rustCrates.${spec//[@.]/_}"
        fi
    done

    if [[ -n $failed ]]; then
        exit 1
    fi
}
