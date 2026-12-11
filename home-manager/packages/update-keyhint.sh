#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

data=$(curl -fsSL https://pypi.org/pypi/keyhint/json)

version=$(jq -r '.info.version' <<< "$data")

url=$(jq -r '
  .urls[] | select(.packagetype == "sdist") | .url
' <<< "$data")

hash=$(nix store prefetch-file --json "$url" | jq -r '.hash')

sed -i -E \
  -e "s|version = \"[^\"]*\";|version = \"$version\";|" \
  -e "s|hash = \"[^\"]*\";|hash = \"$hash\";|" \
  keyhint.nix

echo "KeyHint atualizado para $version"
echo "Hash: $hash"
