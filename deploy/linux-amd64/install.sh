#!/usr/bin/env bash
# Offline installation only. No network, credential prompts or daemon changes.
set -euo pipefail
umask 077
cd -- "$(dirname -- "$0")"

if [[ $(uname -s) != Linux || $(uname -m) != x86_64 ]]; then
    echo "This package requires Linux x86-64." >&2
    exit 1
fi
sha256sum -c SHA256SUMS
bin_dir="${HOME:?}/.local/bin"
config_dir="$HOME/.cc-connect"
target="$bin_dir/cc-connect"
config="$config_dir/config.toml"
mkdir -p -- "$bin_dir" "$config_dir"
tmp=$(mktemp "$bin_dir/.cc-connect.XXXXXXXX")
trap 'rm -f -- "$tmp"' EXIT
gzip -dc cc-connect.gz > "$tmp"
chmod 755 "$tmp"
if [[ -e "$target" || -L "$target" ]]; then
    if ! [[ -f "$target" && -x "$target" ]] || ! cmp -s -- "$tmp" "$target"; then
        echo "Existing installation left unchanged at $target. Review it before installing." >&2
        exit 1
    fi
else
    ln -T -- "$tmp" "$target"
fi
"$target" --version

if [[ -e "$config" || -L "$config" ]]; then
    echo "Existing configuration left unchanged at $config"
else
    (set -C; cat config.example.toml > "$config")
    echo "Edit the four placeholders in $config before starting."
fi
echo "No service was started or changed."
