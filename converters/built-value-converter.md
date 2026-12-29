# BuiltValueConverter

{% hint style="warning" %}
Experimental
{% endhint %}

A Chopper Converter for [built\_value](https://pub.dev/packages/built_value) based serialization.

## Installation

Use `chopper_built_value: ^3.5.0` with Chopper 9. The converter also works
with Chopper 8.7.2 through 8.x and accepts `built_collection` 5.1.1 through 6.x.

Install the runtime dependencies and generators together. Installing
`built_collection` first can select 6.x while `built_value_generator` still
requires 5.x.

### Dart

```bash
dart pub add chopper:^9.0.0 chopper_built_value:^3.5.0 built_value built_collection \
  dev:build_runner dev:built_value_generator dev:chopper_generator:^9.0.0
```

### Flutter

```bash
flutter pub add chopper:^9.0.0 chopper_built_value:^3.5.0 built_value built_collection \
  dev:build_runner dev:built_value_generator dev:chopper_generator:^9.0.0
```

## Getting started

### Built value

Save the following code in `lib/visits.dart`. The two `part` directives let
the builders generate the model, enum and service implementations.

```dart
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';
import 'package:chopper/chopper.dart';

part 'visits.chopper.dart';
part 'visits.g.dart';

abstract class Visit implements Built<Visit, VisitBuilder> {
  int get id;
  String get name;

  static Serializer<Visit> get serializer => _$visitSerializer;

  factory Visit([void Function(VisitBuilder) updates]) = _$Visit;
  Visit._();
}

class VisitType extends EnumClass {
  const VisitType._(super.name);

  @BuiltValueEnumConst(wireName: 'face_to_face')
  static const VisitType faceToFace = _$faceToFace;

  static BuiltSet<VisitType> get values => _$visitTypeValues;
  static VisitType valueOf(String name) => _$visitTypeValueOf(name);
  static Serializer<VisitType> get serializer => _$visitTypeSerializer;
}

@ChopperApi()
abstract class VisitsService extends ChopperService {
  static VisitsService create([ChopperClient? client]) =>
      _$VisitsService(client);

  @GET(path: '/visits')
  Future<Response<BuiltList<Visit>>> visits(@Query('type') VisitType type);
}
```

### Register the serializers

Create `lib/serializers.dart`. Include the response model and the enum used
in the query string.

```dart
import 'package:built_value/serializer.dart';

import 'visits.dart';

part 'serializers.g.dart';

@SerializersFor([Visit, VisitType])
final Serializers serializers = _$serializers;
```

Run both generators from the project root whenever you change the models,
serializers or service.

```bash
dart run build_runner build
```

### Using BuiltValueConverter with Chopper

For an API that returns a JSON array of visits, use `StandardJsonPlugin`.
Save this example in `lib/client.dart` and pass your API's base URL to
`createClient`.

```dart
import 'package:built_value/standard_json_plugin.dart';
import 'package:chopper/chopper.dart';
import 'package:chopper_built_value/chopper_built_value.dart';

import 'serializers.dart';
import 'visits.dart';

ChopperClient createClient(Uri baseUrl) {
  final jsonSerializers =
      (serializers.toBuilder()..addPlugin(StandardJsonPlugin())).build();
  final converter = BuiltValueConverter(jsonSerializers);

  return ChopperClient(
    baseUrl: baseUrl,
    services: [VisitsService.create()],
    converter: converter,
    errorConverter: converter,
  );
}
```

`BuiltValueConverter` also converts query values when used as the client's
`converter` or `parameterConverter`. Calling
`client.getService<VisitsService>().visits(VisitType.faceToFace)` sends
`GET /visits?type=face_to_face`. On success, the response body is a
`BuiltList<Visit>`.

#### Error converter

With `errorConverter` configured, the converter looks for a registered wire
name in the JSON error body, for example `{"$":"ErrorModel"}`. If your API
omits the wire name, register your error model in `@SerializersFor`, regenerate
the serializers and pass `errorType: ErrorModel` to `BuiltValueConverter`.
If that conversion fails, the converter falls back to the decoded JSON body.

See the [Built Value documentation](https://pub.dev/packages/built_value)
for more on models and serializers.
