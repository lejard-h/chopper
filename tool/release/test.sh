#!/usr/bin/env bash
# Exercise release decisions without network access or publisher credentials.
set -euo pipefail
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export GITHUB_OUTPUT="$tmp/plan" REAL_DART
REAL_DART=$(command -v dart)
mkdir -p "$tmp/bin" "$tmp/tool"
cp -R tool/release "$tmp/tool/"
cp tool/compare_versions.dart "$tmp/tool/"
ln -s "$PWD/tool/.dart_tool" "$tmp/tool/.dart_tool"
cd "$tmp"

export PATH="$tmp/bin:$PATH"
cat > bin/dart <<'EOF'
#!/usr/bin/env bash
set -eu
case "$*" in
  "run compare_versions.dart "*) exec "$REAL_DART" "$@" ;;
  "pub publish --dry-run") echo "$PWD" >> ../dry-runs ;;
  "pub publish --force")
    test -s "$XDG_CONFIG_HOME/dart/pub-credentials.json"
    echo "$XDG_CONFIG_HOME" >> ../uploads
    exit "${UPLOAD_RESULT:-0}" ;;
  *) exit 1 ;;
esac
EOF
cat > bin/curl <<'EOF'
#!/usr/bin/env bash
set -eu
head -1 responses
tail -n +2 responses > remaining
mv remaining responses
EOF
printf '#!/usr/bin/env bash\nexit 0\n' > bin/sleep
chmod +x bin/*

expect_failure() {
  if "$@" > failure.log 2>&1; then
    echo "Unexpected success: $*" >&2
    exit 1
  fi
}

git init -q
for pkg in chopper chopper_generator chopper_built_value; do
  mkdir "$pkg"
  printf 'version: 1.0.0\ntopics: [http]\n' > "$pkg/pubspec.yaml"
done
git add -- */pubspec.yaml
base=$(git write-tree)
bash tool/release/preflight.sh "$base"
test ! -e dry-runs
printf 'version: 2.0.0\ntopics: [http]\n' > chopper_generator/pubspec.yaml
printf '## 1.0.0\nOld notes\n' > chopper_generator/CHANGELOG.md
expect_failure bash tool/release/preflight.sh "$base"
printf '## 2.0.0\nNew notes\n## 1.0.0\nOld notes\n' > chopper_generator/CHANGELOG.md
bash tool/release/preflight.sh "$base"
test "$(cat dry-runs)" = "$PWD/chopper_generator"
test "$(cat "$GITHUB_OUTPUT")" = chopper_generator=2.0.0
bash tool/release/notes.sh chopper_generator 2.0.0 > notes
grep -q 'New notes' notes
if grep -q 'Old notes' notes; then exit 1; fi

publish=(bash tool/release/publish.sh chopper_generator 2.0.0)
export CREDENTIAL_JSON='{}'
absent='{"name":"chopper_generator","versions":[{"version":"1.0.0"}]}'
present='{"name":"chopper_generator","versions":[{"version":"2.0.0"}]}'
echo '{}' > responses
expect_failure "${publish[@]}"
test ! -e uploads
printf '%s\n' "$absent" "$absent" "$present" "$present" > responses
"${publish[@]}"
test ! -e "$(cat uploads)/dart/pub-credentials.json"
"${publish[@]}" # Retry after pub.dev succeeded but the GitHub release failed.
test "$(wc -l < uploads)" -eq 1
echo "$absent" > responses
UPLOAD_RESULT=1 expect_failure "${publish[@]}"
test "$(wc -l < uploads)" -eq 2
test ! -e "$(tail -1 uploads)/dart/pub-credentials.json"
