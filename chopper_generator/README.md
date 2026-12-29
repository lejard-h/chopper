# chopper_generator

[![pub package](https://img.shields.io/pub/v/chopper_generator.svg)](https://pub.dev/packages/chopper_generator)

This package provides the code generator for the [Chopper](https://github.com/lejard-h/chopper) package.

Upgrading from Chopper 8? Update the runtime and generator together, migrate
deprecated annotations and check comma-separated queries before regenerating
services. See the [Chopper 9 migration guide](https://github.com/lejard-h/chopper/blob/master/getting-started.md#upgrading-from-chopper-8).

## Installation

Install the Chopper 9 runtime and add the generator and `build_runner` as development dependencies.

```bash
dart pub add chopper:^9.0.0 dev:build_runner dev:chopper_generator:^9.0.0
```

## Usage

After defining services with `@ChopperApi`, generate the `.chopper.dart` files:

```bash
dart run build_runner build
```

For examples please refer to the main [Chopper](https://github.com/lejard-h/chopper) package and/or read the
[documentation](https://hadrien-lejard.gitbook.io/chopper).
