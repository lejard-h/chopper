# CI Setup

The generated GitHub Actions workflow is `.github/workflows/dart.yml`.

## Generating the CI config

The workflow is generated from `mono_repo.yaml` with
[`mono_repo`](https://pub.dev/packages/mono_repo). The committed workflow
currently records `package:mono_repo` version `6.7.2`.

After changing `mono_repo.yaml` or package test/analyze coverage, regenerate the
workflow:

```bash
dart pub global activate mono_repo 6.7.2
dart pub global run mono_repo generate
```

Validate that the committed workflow is in sync:

```bash
dart pub global run mono_repo generate --validate
```

## Test workflows

`dart.yml` runs formatting, analysis and Chrome tests on stable Dart.
`coverage.yml` runs the stable VM tests once per package. To run these locally,
activate `coverage` with `dart pub global activate coverage`, then run
`dart pub global run coverage:test_with_coverage` inside each package.
Only the upload is skipped on Dependabot and fork PRs or when the Actions
secret `CODECOV_TOKEN` is unavailable. Upload errors fail the job.
The generator's subprocess tests can produce an empty LCOV file.

`minimum_dart.yml` runs analyze and tests with the minimum Dart SDK declared in each package's `pubspec.yaml`.

## Releases

For each version bump, put the matching `## x.y.z` heading and release notes
first in the package changelog. The dry-run workflow compares against the PR
base commit. On pushes to `master`, the same checks run against the commit
before the push. Keep the tracked `pubspec_overrides.yaml` files so pub can
resolve the runtime and generator together before either is hosted.

After all dry runs pass, the publish workflow releases Chopper, the generator
and the Built Value converter in order, skipping unchanged versions. Each job
waits for its version to appear in pub.dev's package listing before tagging the
release commit. If a job fails, check pub.dev and rerun the failed jobs on
the same commit. An already hosted version skips upload and resumes at the
GitHub release step. The last job builds a fresh consumer with exact hosted
versions and no local overrides.

Run `dart pub get` in `tool`, then `bash tool/release/test.sh` from the root to
test version selection, release notes and retries with simulated uploads.
