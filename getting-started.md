# Getting started

## How does Chopper work?

Due to limitations in Dart on Flutter and the Web browser, Chopper doesn't use reflection. Instead, it uses code
generation with the help of the [build](https://pub.dev/packages/build) and [source_gen](https://pub.dev/packages/source_gen) packages from the Dart Team.

## Installation

Add `chopper` as a dependency and `chopper_generator` plus `build_runner` as development dependencies.

For a Dart package, run:

```bash
dart pub add chopper:^9.0.0 dev:build_runner dev:chopper_generator:^9.0.0
```

For a Flutter app, run:

```bash
flutter pub add chopper:^9.0.0 dev:build_runner dev:chopper_generator:^9.0.0
```

For Chopper 9 on Dart 3.9 or later, you can also edit `pubspec.yaml` directly.

```yaml
# pubspec.yaml

dependencies:
  chopper: ^9.0.0

dev_dependencies:
  build_runner: ^2.10.4
  chopper_generator: ^9.0.0
```

Run `dart pub get` or `flutter pub get` to start using Chopper in your project.

## Upgrading from Chopper 8

1. Upgrade both `chopper` and `chopper_generator` to `^9.0.0`. If you use the Built Value converter, upgrade `chopper_built_value` to `^3.5.0`.
2. Replace `@Get()`, `@Post()`, `@Put()`, `@Delete()`, `@Patch()`, `@Head()` and `@Options()` with `@GET()`, `@POST()`, `@PUT()`, `@DELETE()`, `@PATCH()`, `@HEAD()` and `@OPTIONS()`. Lowercase shorthands such as `@get` and constants such as `HttpMethod.Get` still work.
3. In annotations, `Request` and `copyWith`, replace `useBrackets: true` with `listFormat: ListFormat.brackets`. For `false`, use `ListFormat.repeat` or omit the option on a new request. If you specified both options, keep the existing `listFormat`.
4. Run `dart pub get` and `dart run build_runner build` to regenerate all `.chopper.dart` files.
5. Check [comma-separated query parameters](requests.md#comma-separated-lists-in-chopper-9) if your server, URL signatures or tests depend on the exact query string.

## Define your API

### ChopperApi

To define a client, use the `@ChopperApi` annotation on an abstract class that extends the `ChopperService` class.

```dart
// lib/todos_list_service.dart
import 'package:chopper/chopper.dart';

part 'todos_list_service.chopper.dart';

@ChopperApi(baseUrl: '/todos')
abstract class TodosListService extends ChopperService {
  static TodosListService create([ChopperClient? client]) =>
      _$TodosListService(client);

  @GET()
  Future<Response> getTodos();
}
```

The `@ChopperApi` annotation takes one optional parameter - the `baseUrl` - that
will prefix all the request URLs defined in the class.

> There's an exception from this behavior described in the [Requests](requests.md) section of the documentation.

### Defining a request

Annotate each abstract request method with `@GET()`, `@POST()`, `@PUT()`,
`@PATCH()`, `@DELETE()`, `@HEAD()`, `@OPTIONS()` or [`@QUERY()`](requests.md#http-query-requests).
Use `@QUERY()` for an HTTP QUERY request with a body and `@Query()` for a URL
query parameter.

Request methods must return values of the type `Future<Response>`, `Future<Response<SomeType>>` or `Future<SomeType>`.
The `Response` class is a wrapper around the HTTP response that contains the response body, status code and error, if any.

This class can be omitted if only a non-null response body is needed. When omitting the `Response` class, Chopper
returns `response.bodyOrThrow`, so an unsuccessful response (`statusCode < 200 || statusCode >= 300`) throws the
response error when it is an `Exception`, otherwise a `ChopperHttpException`. A successful response whose converted
body is `null` also throws a `ChopperHttpException`; use `Future<Response<T>>` and read `response.body` directly for
endpoints where a successful `null` body is expected, such as HTTP 204/no-content responses.

The example above returns a raw `Response`. If your converter decodes a list
of `Todo` objects, you can replace the method with either of these declarations.

```dart
@GET()
Future<Response<List<Todo>>> getTodos();
```

or

```dart
@GET()
Future<List<Todo>> getTodos();
```

URL manipulation with dynamic path and query parameters is also supported. To learn more, see the [Requests](requests.md)
section of the documentation.

## Generate the service

Run the following command from the directory containing your `pubspec.yaml`.

```bash
dart run build_runner build
```

This creates `lib/todos_list_service.chopper.dart` for the service above.
Rerun the command after changing the service, or use `dart run build_runner watch`
during development.

## Defining a ChopperClient

After defining one or more `ChopperService`s, bind instances of them to a `ChopperClient`. The `ChopperClient` provides
the base URL for every service and is responsible for applying [interceptors](interceptors.md) and [converters](converters/converters.md) on the requests it handles.

The following example uses the original `Future<Response>` declaration.

```dart
// lib/main.dart
import 'package:chopper/chopper.dart';

import 'todos_list_service.dart';

Future<void> main() async {
  final chopper = ChopperClient(
    baseUrl: Uri.parse('http://my-server:8000'),
    services: [TodosListService.create()],
  );

  try {
    final service = chopper.getService<TodosListService>();
    final response = await service.getTodos();
    if (response.isSuccessful) {
      print(response.body);
    } else {
      print('HTTP ${response.statusCode}: ${response.error}');
    }
  } finally {
    chopper.dispose();
  }
}
```

Handle I/O and other exceptions by surrounding requests with `try-catch` blocks.
