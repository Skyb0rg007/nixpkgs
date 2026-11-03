#! /usr/bin/env nix-shell
#! nix-shell -i bash -p common-updater-scripts prefetch-npm-deps jq sd
#shellcheck shell=bash

set -xeu -o pipefail

PACKAGE_DIR="$(realpath "$(dirname "$0")")"
cd "$PACKAGE_DIR/.."
while ! test -f default.nix; do cd ..; done
NIXPKGS_DIR="$PWD"

new_version="$(
  list-git-tags --url=https://github.com/CollaboraOnline/online |
    grep --perl-regex --only-matching '^coda-\K[0-9.-]+$' |
    sort --version-sort |
    tail -n1
)"

cd "$NIXPKGS_DIR"
update-source-version collabora-desktop "$new_version"

# The lockfile may need patches; fail if they no longer apply.
src="$(nix-build --no-link --expr "with import $NIXPKGS_DIR { }; applyPatches { inherit (collabora-desktop) src patches; }")"

prev_npm_hash="$(
  nix-instantiate "$NIXPKGS_DIR" \
    --eval --json \
    -A collabora-desktop.npmDeps.hash |
    jq -r .
)"
new_npm_hash="$(prefetch-npm-deps "$src/browser/npm-shrinkwrap.json.in")"

sd --fixed-strings "$prev_npm_hash" "$new_npm_hash" "$PACKAGE_DIR/package.nix"
