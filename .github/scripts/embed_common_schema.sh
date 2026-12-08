#!/usr/bin/env bash
# Replaces the values.schema.json of each given chart with the full bundled `common` schema
# for the `common` version that the chart references in its Chart.yaml.
#
# In the repository, values.schema.json only holds a file $ref to
# charts/library/common/values.schema.json, because Helm does not allow URLs as $ref.
# Helm resolves that $ref relative to the filesystem root and not to the chart, so the file
# must be replaced before `helm lint`, `helm template`, `ct install` and packaging.
# Do not commit the result.
#
# Usage: embed_common_schema.sh <chart-dir>...
set -euo pipefail

SCHEMA_BASE_URL="${SCHEMA_BASE_URL:-https://raw.githubusercontent.com/trueforge-org/websites/refs/heads/main/truecharts/public/schemas/common}"
COMMON_DIR="${COMMON_DIR:-charts/library/common}"

if [[ $# -eq 0 ]]; then
  echo "Usage: $0 <chart-dir>..." >&2
  exit 1
fi

cache_dir="$(mktemp -d)"
trap 'rm -rf "$cache_dir"' EXIT

local_version=""
if [[ -f "$COMMON_DIR/Chart.yaml" ]]; then
  local_version="$(awk '/^version:/ { print $2; exit }' "$COMMON_DIR/Chart.yaml")"
fi

# Version of the `common` dependency of a chart
common_version() {
  awk '
    /^dependencies:/ { in_deps = 1; next }
    in_deps && /^[^ #-]/ { in_deps = 0 }
    in_deps && /^[ ]*-?[ ]*name:[ ]*common[ ]*$/ { found = 1; next }
    in_deps && found && /^[ ]*version:/ { gsub(/["'\'']/, "", $2); print $2; exit }
    in_deps && found && /^[ ]*-[ ]*name:/ { found = 0 }
  ' "$1/Chart.yaml"
}

# Prints the path of the schema file for a common version, fetching it once per version
schema_for_version() {
  local version="$1"
  local target="$cache_dir/$version.schema.json"

  if [[ ! -s "$target" ]]; then
    if [[ "$version" == "$local_version" && -f "$COMMON_DIR/values.schema.json" ]]; then
      # Not published yet while releasing, and identical to what will be published
      cp "$COMMON_DIR/values.schema.json" "$target"
    else
      curl -fsSL --retry 3 --retry-delay 2 -o "$target" "$SCHEMA_BASE_URL/$version.schema.json"
    fi
    jq -e . "$target" > /dev/null
  fi
  echo "$target"
}

for chart in "$@"; do
  chart="${chart%/}"
  [[ -f "$chart/values.schema.json" ]] || { echo "Skipping $chart: no values.schema.json"; continue; }

  version="$(common_version "$chart")"
  if [[ -z "$version" ]]; then
    echo "Skipping $chart: no common dependency"
    continue
  fi
  # Only released versions, so not a range or file:// dependency like common-test has
  if [[ ! "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    echo "Skipping $chart: common version '$version' is not a released version"
    continue
  fi

  schema="$(schema_for_version "$version")"
  tmp="$(mktemp "$chart/.values.schema.json.XXXXXX")"
  cp "$schema" "$tmp"
  chmod 644 "$tmp"
  mv "$tmp" "$chart/values.schema.json"
  echo "Embedded common $version schema in $chart"
done
