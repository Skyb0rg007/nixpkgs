#!/usr/bin/env nix-shell
#!nix-shell -i bash -p cargo
# Updates a crate in Cargo.lock to the newest compatible version: ./update.sh rustls@0.23
# Cargo only changes its dependencies if it has to, so that not all of the hooks change.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"

oldLockfile="$(<Cargo.lock)"
oldVersion="$(cargo pkgid "$1")"

cargo update --package "$1"

# Cargo can change dependencies even if there is no new version.
if [[ $(cargo pkgid "$1") == "$oldVersion" ]]; then
    printf '%s\n' "$oldLockfile" > Cargo.lock
fi
