#!/usr/bin/env bash
set -euo pipefail

flake_ref="${1:-.#libmwebd}"

nix build "$flake_ref" --no-link
# --rebuild asks Nix to rebuild an existing output and compare it with the
# registered store result. Nix fails if the second result differs.
nix build "$flake_ref" --no-link --rebuild

output_path="$(nix path-info "$flake_ref")"
sha256sum "$output_path/lib/libmwebd.so"
