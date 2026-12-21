#!/bin/bash
set -euo pipefail

[[ $# -le 1 ]] || { printf 'Usage: %s [BIN_DIRECTORY]\n' "$0" >&2; exit 1; }
source_dir=$(cd "$(dirname "$0")" && pwd -P)
target_dir=${1:-"$HOME/.local/bin"}
/bin/mkdir -p "$target_dir"
/usr/bin/install -m 755 "$source_dir/bin/wireguard" "$target_dir/wireguard"
printf 'Installed %s/wireguard.\n' "$target_dir"
