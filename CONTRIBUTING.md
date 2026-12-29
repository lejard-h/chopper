# Contributing

Thank you for your interest in contributing to this project. This project relies on the help of volunteer developers for
its development and maintenance.

Before making any changes to this repository, please first discuss the proposed changes with the repository owners
through an issue, email, or any other appropriate method of communication.

Please note that a [code of conduct](CODE-OF-CONDUCT.md) is in place and should be adhered to during all interactions
related to the project.

## Dart version support

Currently, the packages require Dart SDK 3.9.0 or newer, as declared in each package's `pubspec.yaml`. Once a new Dart
version is released, we will aim to support it as soon as possible. If you encounter any issues with a new Dart version,
please create an issue in the repository.

## Flutter support

For Flutter projects, use Flutter 3.35.0 or newer, which includes Dart SDK
3.9.0 or newer. We prioritize maintaining compatibility with supported Dart and
Flutter versions for a smooth user experience.

## Testing

Given the critical nature of correctly generating HTTP requests and handling API responses in the Chopper package, and
the potential for security vulnerabilities if this is not done correctly or consistently across platforms and versions
of Dart and Flutter, thorough testing is of utmost importance. Please remember to write tests for any new code you
create, using the [test](https://pub.dev/packages/test) package for all test cases.

### Running the test suite

Run the runtime and Built Value tests on the Dart VM and in Chrome.
The generator test runs on the VM because it starts `build_runner` in a subprocess.

```bash
git clone https://github.com/lejard-h/chopper.git
cd chopper

pushd chopper
dart pub get
dart test --platform vm
dart test --platform chrome
popd

pushd chopper_generator
dart pub get
dart test --platform vm
popd

pushd chopper_built_value
dart pub get
dart test --platform vm
dart test --platform chrome
popd
```

### Running the test suite with coverage

From the repository root, use the following Make targets to generate HTML
coverage reports. They require `lcov` and `genhtml`. The generator's subprocess
test can produce an empty coverage report, so run it as shown above.

```bash
pushd chopper
make show_test_coverage
popd

pushd chopper_built_value
make show_test_coverage
popd
```

To check the converter against both supported `built_collection` majors,
run the consumer tests on stable Dart from the repository root.

```bash
bash tool/test_built_value_consumer.sh checkout 5.1.1
bash tool/test_built_value_consumer.sh checkout 6.0.0
```

## Submitting changes

To contribute to this project, please submit a new pull request and provide a clear list of your changes. For guidance
on creating pull requests, you can refer to this resource. When sending a pull request, we highly appreciate the
inclusion of tests, as we strive to enhance our test coverage.
Following our coding conventions is essential, and it would be ideal if you ensure that each commit focuses on a single
feature. For commits, please write clear log messages. While concise one-line messages are suitable for small changes,
more substantial modifications should follow a format similar to the example below:

```bash
git commit -m "A brief summary of the commit

A paragraph describing what changed and its impact."
```

## Coding standards

Run the same formatting and analysis checks as CI from the repository root.

```bash
make -C chopper check_style
make -C chopper_generator check_style
make -C chopper_built_value check_style
```

Thanks!
