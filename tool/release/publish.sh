#!/usr/bin/env bash
set -euo pipefail

package=$1
version=$2
# Keep credentials out of child processes other than pub.
credentials=${CREDENTIAL_JSON:-}
unset CREDENTIAL_JSON
[[ $(yq -er '.version' "$package/pubspec.yaml") == "$version" ]]

# Only a valid package listing can establish that a version is absent.
hosted_state() {
  curl -fsS --max-time 20 --retry 2 "https://pub.dev/api/packages/$package" |
    jq -er --arg package "$package" --arg version "$version" '
      if .name != $package or (.versions | type) != "array" or (.versions | length) == 0
          or any(.versions[]; (.version | type) != "string")
        then error("Unexpected pub.dev response")
      elif any(.versions[]; .version == $version and .retracted == true)
        then error("Version has been retracted")
      elif any(.versions[]; .version == $version) then "published"
      else "absent" end'
}

state=$(hosted_state)
if [[ "$state" == published ]]; then
  echo "$package $version is already on pub.dev. Continuing with the GitHub release."
  exit 0
fi

(
  : "${credentials:?Missing pub.dev credentials}"
  export XDG_CONFIG_HOME
  XDG_CONFIG_HOME=$(mktemp -d)
  trap 'rm -rf "$XDG_CONFIG_HOME"' EXIT
  mkdir "$XDG_CONFIG_HOME/dart"
  printf '%s' "$credentials" > "$XDG_CONFIG_HOME/dart/pub-credentials.json"
  cd "$package"
  dart pub publish --force
)

for attempt in {1..18}; do
  echo "Waiting for $package $version on pub.dev ($attempt/18)"
  state=$(hosted_state)
  if [[ "$state" == published ]]; then exit 0; fi
  sleep 10
done
echo "Timed out waiting for $package $version on pub.dev" >&2
exit 1
