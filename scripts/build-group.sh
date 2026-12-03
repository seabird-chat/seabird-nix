#!/usr/bin/env bash
set -euo pipefail

# Build and push each package in a legacyPackages group to Attic one at a time
# so completed packages stay cached if the run is interrupted.
group="$1"
system=$(nix eval --raw --impure --expr builtins.currentSystem)
pkgs=$(nix eval --raw ".#legacyPackages.${system}.${group}" --apply 'p: builtins.concatStringsSep " " (builtins.attrNames p)')

attic login elwert "$ATTIC_ENDPOINT" "$ATTIC_TOKEN"
attic use elwert:seabird

for pkg in $pkgs; do
  nix build ".#legacyPackages.${system}.${group}.${pkg}"
  attic push elwert:seabird ./result
done
