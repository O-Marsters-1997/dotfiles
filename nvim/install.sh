#!/usr/bin/env bash
set -euo pipefail

version="v1.151.0"
sha256="e106f4b93e28240a6d02587709c9b243b866f0fa4a2db3fc44d6e7f69bef27d4"
dest="${XDG_DATA_HOME:-$HOME/.local/share}/nvim/js-debug"

if [ "$(cat "$dest/VERSION" 2>/dev/null)" = "$version" ]; then
  echo "js-debug $version already installed"
  exit 0
fi

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
tarball="$tmp/js-debug.tar.gz"

curl -fsSL -o "$tarball" \
  "https://github.com/microsoft/vscode-js-debug/releases/download/$version/js-debug-dap-$version.tar.gz"
echo "$sha256  $tarball" | shasum -a 256 -c -
tar -xzf "$tarball" -C "$tmp"

rm -rf "$dest"
mkdir -p "$(dirname "$dest")"
mv "$tmp/js-debug" "$dest"
echo "$version" > "$dest/VERSION"
echo "installed js-debug $version -> $dest"
