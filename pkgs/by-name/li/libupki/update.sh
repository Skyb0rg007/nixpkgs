#!/usr/bin/env nix-shell
#!nix-shell -i bash -p cargo crate2nix curl git jq nix nix-update nixfmt python3

# Updates both libupki and upki, which are built from the same source.
#
# Usage: update.sh [version]

set -euo pipefail

nixpkgs=$(git rev-parse --show-toplevel)
dir=$nixpkgs/pkgs/by-name/li/libupki

version=${1:-$(
  curl -fsSL ${GITHUB_TOKEN:+-u ":$GITHUB_TOKEN"} \
    https://api.github.com/repos/rustls/upki/releases/latest | jq -r '.tag_name | ltrimstr("v")'
)}

if [[ -z ${1:-} && $version == "${UPDATE_NIX_OLD_VERSION:-}" ]]; then
  echo "upki is up to date" >&2
  exit
fi

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

prefetched=$(nix --extra-experimental-features "nix-command flakes" \
  flake prefetch --json "github:rustls/upki/v$version")
hash=$(jq -r .hash <<< "$prefetched")
cp -r --no-preserve=mode "$(jq -r .storePath <<< "$prefetched")" "$tmp/upki"

# libupki is built with the rustc binaries pinned in package.nix
msrv=$(sed -n 's/^rust-version = "\(.*\)"$/\1/p' "$tmp/upki/Cargo.toml")
pinned=$(sed -n 's/^  bootstrapVersion = "\(.*\)";$/\1/p' "$dir/package.nix")
if [[ -z $msrv || -z $pinned ]]; then
  echo "could not find upki's rust-version or the pinned rustc version" >&2
  exit 1
fi
if [[ $(printf '%s\n' "$msrv" "$pinned" | sort -V | head -n 1) != "$msrv" ]]; then
  echo "upki $version needs Rust $msrv, but libupki is built with $pinned:" \
    "update bootstrapVersion and bootstrapHashes in package.nix" >&2
  exit 1
fi

# Remove everything that the C library does not need from the manifests. The
# versions in Cargo.lock are preserved.
python3 -I - "$tmp/upki" << 'PYTHON'
import pathlib, re, sys

root = pathlib.Path(sys.argv[1])

workspace = root / "Cargo.toml"
text, count = re.subn(r"(?s)^members = \[.*?\]", 'members = ["upki"]', workspace.read_text(), flags=re.M)
assert count == 1, "could not find the workspace members"
workspace.write_text(text)

package = root / "upki" / "Cargo.toml"
text = package.read_text()
text = re.sub(r"(?ms)^\[dev-dependencies\]\n.*?(?=^\[)", "", text)
text = re.sub(r"(?m)^(fetch|fetch-native-tls|__fetch) = .*\n", "", text)
text = re.sub(r"(?m)^.*optional = true.*\n", "", text)
package.write_text(text)
PYTHON

(
  cd "$tmp/upki"
  # Drop what is now unused from Cargo.lock
  cargo metadata --format-version 1 > /dev/null
  crate2nix generate --no-default-features --features capi
)

# Files in pkgs/by-name must not refer to anything outside of their directory,
# nor to files that do not exist. package.nix takes care of pkgs and upki's src.
python3 -I - "$tmp/upki/Cargo.nix" << 'PYTHON'
import pathlib, re, sys

path = pathlib.Path(sys.argv[1])
text = path.read_text()
for pattern, replacement in [
    (r"\{ nixpkgs \? <nixpkgs>\n, pkgs \? import nixpkgs \{ config = \{\}; \}\n", "{ pkgs\n"),
    (r"(?s)\? if builtins\.pathExists \./crate-config\.nix\n.*?else \{\}\n", "? {}\n"),
    (r"\n *src = lib\.cleanSourceWith \{[^\n]*src = \./upki; \};", ""),
]:
    text, count = re.subn(pattern, replacement, text)
    assert count == 1, f"could not find {pattern}"
path.write_text(text)
PYTHON

nixfmt "$tmp/upki/Cargo.nix"
cp "$tmp/upki/Cargo.nix" "$dir/Cargo.nix"
sed -i "s|hash = \"sha256-.*\"|hash = \"$hash\"|" "$dir/package.nix"

# The version comes from Cargo.nix, so only cargoHash is left.
cd "$nixpkgs"
nix-update --version=skip upki
