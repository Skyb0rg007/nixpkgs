#!/usr/bin/env python3
"""
Prune the hub index used in the crowdsec NixOS tests to only include the
items that the tests install plus their transitive dependencies.

Usage: ./prune-hub-index.py [path/to/.index.json]
"""

import json
import subprocess
import sys
from pathlib import Path

here = Path(__file__).resolve().parent
nixpkgs = here.parents[2]
index_path = Path(sys.argv[1]) if len(sys.argv) > 1 else here / "data/hub/.index.json"

# The `services.crowdsec.hub` settings of every node of every crowdsec test
wanted_expr = f"""
let
  pkgs = import {nixpkgs} {{ }};
  inherit (pkgs) lib;
in
lib.concatMap (
  test: map (node: node.services.crowdsec.hub) (lib.attrValues test.nodes)
) (lib.attrValues pkgs.nixosTests.crowdsec)
"""
wanted = json.loads(
    subprocess.run(
        ["nix-instantiate", "--eval", "--strict", "--json", "--expr", wanted_expr],
        check=True,
        capture_output=True,
        text=True,
    ).stdout
)

index = json.loads(index_path.read_text())
kinds = list(index)

# Items reference their dependencies by kind, e.g. a collection has a
# "parsers" list naming parsers.
keep: dict[str, set[str]] = {kind: set() for kind in kinds}
todo = [(kind, name) for hub in wanted for kind, names in hub.items() for name in names]
while todo:
    kind, name = todo.pop()
    if name in keep[kind]:
        continue
    if name not in index[kind]:
        sys.exit(f"{kind} {name} is not in {index_path}")
    keep[kind].add(name)
    item = index[kind][name]
    todo += [(dep_kind, dep) for dep_kind in kinds for dep in item.get(dep_kind) or []]

pruned = {}
for kind in kinds:
    pruned[kind] = {}
    for name, item in index[kind].items():
        if name not in keep[kind]:
            continue
        item = dict(item)
        # Only the current version is ever installed in the tests
        item["versions"] = {item["version"]: item["versions"][item["version"]]}
        pruned[kind][name] = item

index_path.write_text(json.dumps(pruned, indent=2) + "\n")
print({kind: len(names) for kind, names in pruned.items()})
