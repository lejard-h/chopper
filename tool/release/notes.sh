#!/usr/bin/env bash
set -euo pipefail

package=$1
version=$2
awk -v version="$version" '
  /^##[[:space:]]/ {
    if (found) exit
    if ($2 != version) exit 1
    found = 1
  }
  found { print }
  found && NF && !/^##[[:space:]]/ { body = 1 }
  END { if (!body) exit 1 }
' "$package/CHANGELOG.md" || {
  echo "Expected a non-empty first section for $version in $package/CHANGELOG.md" >&2
  exit 1
}
url="https://pub.dev/packages/$package/versions/$version"
printf '\n[%s](%s)\n' "$url" "$url"
