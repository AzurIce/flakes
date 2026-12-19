#!/usr/bin/env bash
# The download directory includes a build ID absent from the latest endpoint.
set -euo pipefail

base=https://storage.googleapis.com/antigravity-public/antigravity-cli
version=$(curl -fsSL --retry 3 "$base/latest")
curl -fsSL --retry 3 "$base/$version/manifest.json" |
  jq -er --arg version "$version" --arg platform "$1" '
    select(.version == $version)
    | .platforms[$platform].url
    | split("/")[-3]
    | select(startswith($version + "-") and test("-[0-9]+$"))
  '
