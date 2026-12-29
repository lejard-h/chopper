# chopper_built_value

[![pub package](https://img.shields.io/pub/v/chopper_built_value.svg)](https://pub.dev/packages/chopper_built_value)

A `built_value` based converter for [Chopper](https://github.com/lejard-h/chopper).

Version 3.5.0 works with Chopper 8.7.2 through 9.x and `built_collection`
5.1.1 through 6.x. Let pub choose a version compatible with your serializer generator.

## Installation

For a new Chopper 9 project, install the dependencies and generators together
so pub can select a compatible version of `built_collection`.

```bash
dart pub add chopper:^9.0.0 chopper_built_value:^3.5.0 built_value built_collection \
  dev:build_runner dev:built_value_generator dev:chopper_generator:^9.0.0
```

After defining your models, serializers and services, run `dart run build_runner build`.

## Usage

Create the converter with your generated `Serializers` collection and pass it to
`ChopperClient`:

```dart
final jsonSerializers = (serializers.toBuilder()..addPlugin(StandardJsonPlugin())).build();

final converter = BuiltValueConverter(jsonSerializers);

final client = ChopperClient(
  baseUrl: Uri.parse('https://api.example.com'),
  converter: converter,
  errorConverter: converter,
);
```

`BuiltValueConverter` can also convert query parameters. When used as the
client's `converter` or `parameterConverter`, built_value enum classes are
serialized with their configured wire names.

See the
full [BuiltValueConverter documentation](https://hadrien-lejard.gitbook.io/chopper/converters/built-value-converter)
for model setup and error conversion examples.
