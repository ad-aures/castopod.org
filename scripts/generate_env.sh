#!/bin/bash
set -euo pipefail

# Install jq to traverse json
apt-get update && apt-get install jq -y -qq

echo "Getting latest Castopod version and package urls ..."

releases_url="https://codeberg.org/api/v1/repos/adaures/castopod/releases"
releases_json=$(curl -fsSL "$releases_url")

castopod_version=$(printf '%s\n' "$releases_json" | jq -r '.[0].tag_name // empty')

if [[ -z "$castopod_version" ]]; then
  echo "Failed to parse release metadata from Codeberg API." >&2
  exit 1
fi

CASTOPOD_PACKAGE_URL=$(
  printf '%s\n' "$releases_json" \
    | jq -r '.[0].assets[]?.browser_download_url // empty' \
    | grep -E '\.zip$' \
    | head -n 1 \
    || true
)

if [[ -z "$CASTOPOD_PACKAGE_URL" ]]; then
  echo "No .zip asset URL found in latest Castopod release." >&2
  exit 1
fi

# strip only a leading 'v' if present
CASTOPOD_VERSION_NO_V="${castopod_version#v}"

echo "Done"

echo "Creating .env file ..."

{
  printf 'PUBLIC_CASTOPOD_VERSION="%s"\n' "$CASTOPOD_VERSION_NO_V"
  printf 'PUBLIC_CASTOPOD_PACKAGE_URL="%s"\n' "$CASTOPOD_PACKAGE_URL"
} > .env

echo "Done"
