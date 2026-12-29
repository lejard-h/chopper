#!/usr/bin/env bash
set -euo pipefail

consumer=$(mktemp -d)
trap 'rm -rf "$consumer"' EXIT
mkdir "$consumer/lib"
cp chopper/example/definition.dart "$consumer/lib/"
sdk=$(yq -er '.environment.sdk' chopper/pubspec.yaml)
runtime=$(yq -er '.version' chopper/pubspec.yaml)
converter=$(yq -er '.version' chopper_built_value/pubspec.yaml)
generator=$(yq -er '.version' chopper_generator/pubspec.yaml)
builder=$(yq -er '.dev_dependencies.build_runner' chopper/pubspec.yaml)
cat > "$consumer/pubspec.yaml" <<EOF
name: chopper_release_smoke
publish_to: none
environment:
  sdk: '$sdk'
dependencies:
  chopper: '$runtime'
  chopper_built_value: '$converter'
dev_dependencies:
  chopper_generator: '$generator'
  build_runner: '$builder'
EOF
cd "$consumer"
dart pub get
dart run build_runner build
test -s lib/definition.chopper.dart
dart analyze --fatal-infos .
