#!/usr/bin/env bash
set -euo pipefail

base=${1:?Expected the PR base or pre-push commit}
for package in chopper chopper_generator chopper_built_value; do
  manifest="$package/pubspec.yaml"
  previous=$(git show "$base:$manifest" | yq -er '.version')
  version=$(yq -er '.version' "$manifest")
  bumped=$(cd tool && dart run compare_versions.dart "$version" "$previous")
  if [[ "$bumped" == 0 ]]; then
    echo "Skipping $package ($previous -> $version)"
    continue
  fi
  [[ "$bumped" == 1 ]]
  echo "Checking $package $version"
  yq -o=json '.topics' "$manifest" | jq -e '
    type == "array" and length > 0 and all(.[]; test("^[a-z][a-z0-9-]*[a-z0-9]$"))
  ' >/dev/null || { echo "Invalid pub.dev topics in $manifest" >&2; exit 1; }
  bash tool/release/notes.sh "$package" "$version" >/dev/null
  # Keep pubspec_overrides.yaml for the runtime/generator bootstrap.
  (cd "$package" && dart pub publish --dry-run)
  echo "$package=$version" >> "$GITHUB_OUTPUT"
done
