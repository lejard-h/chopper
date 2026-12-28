#!/usr/bin/env bash
set -euo pipefail

runtime=${1:?Expected a hosted Chopper version or checkout}
collection=${2:?Expected a built_collection version}
consumer=$(mktemp -d)
trap 'rm -rf "$consumer"' EXIT

# Use the checked-in serializers. The converter's dev dependency on
# built_value_generator would otherwise restrict the solve to built_collection 5.
cp -R chopper_built_value/test "$consumer/"
cat > "$consumer/pubspec.yaml" <<EOF
name: chopper_converter_consumer
publish_to: none
environment:
  sdk: ^3.9.0
dependencies:
  chopper_built_value:
    path: "$PWD/chopper_built_value"
  built_collection: "$collection"
dev_dependencies:
  test: ^1.28.0
EOF
if [[ "$runtime" == checkout ]]; then
  printf 'dependency_overrides:\n  chopper:\n    path: "%s/chopper"\n' "$PWD" >> "$consumer/pubspec.yaml"
else
  printf '  chopper: "%s"\n' "$runtime" >> "$consumer/pubspec.yaml"
fi

cd "$consumer"
dart pub get
dart test
dart test -p chrome
