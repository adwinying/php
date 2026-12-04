#!/usr/bin/env bash
# Lists static-php-cli v3 CLI archives as "<version>\t<url>\t<release asset name>".
# Upstream archives are immutable: a rebuild is published as php-<ver>-<N>-cli-...,
# so only the highest revision per version and platform is listed.
set -euo pipefail

host=https://dl.static-php.dev
for variant in bulk spc-max; do
  curl -fsSL "$host/v3/php-bin/$variant/?format=json"
done | jq -rs --arg host "$host" '
  add
  | map(
      . as $file
      | .name
      | capture("^php-(?<version>\\d+\\.\\d+\\.\\d+)(-(?<rev>\\d+))?-cli-(?<platform>.+)\\.(?<ext>tar\\.gz|zip)$")?
      | . + {path: $file.full_path}
    )
  | group_by([.version, .platform])
  | map(max_by(.rev // "0" | tonumber))
  | .[]
  | [.version, $host + .path, "php-\(.version)-\(.platform).\(.ext)"]
  | @tsv
'
