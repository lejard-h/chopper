import 'dart:async';

import 'package:chopper/chopper.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

part 'annotations_test.chopper.dart';

@ChopperApi(baseUrl: '/verbs')
abstract class VerbAnnotationService extends ChopperService {
  @GET(path: '/get', listFormat: ListFormat.brackets)
  Future<Response<dynamic>> testGet(@Query('ids') List<int> ids);

  @QUERY(path: '/query', listFormat: ListFormat.brackets)
  Future<Response<dynamic>> testQuery(
    @Query('ids') List<int> ids,
    @Body() String body,
  );

  @POST(path: '/post', listFormat: ListFormat.brackets)
  Future<Response<dynamic>> testPost(
    @Query('ids') List<int> ids,
    @Body() String body,
  );

  @PUT(path: '/put', listFormat: ListFormat.brackets)
  Future<Response<dynamic>> testPut(
    @Query('ids') List<int> ids,
    @Body() String body,
  );

  @DELETE(path: '/delete', listFormat: ListFormat.brackets)
  Future<Response<dynamic>> testDelete(@Query('ids') List<int> ids);

  @PATCH(path: '/patch', listFormat: ListFormat.brackets)
  Future<Response<dynamic>> testPatch(
    @Query('ids') List<int> ids,
    @Body() String body,
  );

  @HEAD(path: '/head', listFormat: ListFormat.brackets)
  Future<Response<dynamic>> testHead(@Query('ids') List<int> ids);

  @OPTIONS(path: '/options', listFormat: ListFormat.brackets)
  Future<Response<dynamic>> testOptions(@Query('ids') List<int> ids);
}

@ChopperApi(baseUrl: '/lists')
abstract class ListFormatService extends ChopperService {
  @GET(path: '/default')
  Future<Response<dynamic>> testDefault(@Query('ids') List<int> ids);

  @GET(path: '/repeat', listFormat: ListFormat.repeat)
  Future<Response<dynamic>> testRepeat(@Query('ids') List<int> ids);

  @GET(path: '/brackets', listFormat: ListFormat.brackets)
  Future<Response<dynamic>> testBrackets(@Query('ids') List<int> ids);

  @GET(path: '/indices', listFormat: ListFormat.indices)
  Future<Response<dynamic>> testIndices(@Query('ids') List<int> ids);

  @GET(path: '/comma', listFormat: ListFormat.comma)
  Future<Response<dynamic>> testComma(@Query('ids') List<int> ids);
}

@ChopperApi(baseUrl: '/shorthand')
abstract class ShorthandAnnotationService extends ChopperService {
  @get
  Future<Response<dynamic>> testGetShorthand();

  @httpQuery
  Future<Response<dynamic>> testHttpQueryShorthand(@body dynamic body);

  @post
  Future<Response<dynamic>> testPostShorthand(@body dynamic body);

  @put
  Future<Response<dynamic>> testPutShorthand(@body dynamic body);

  @patch
  Future<Response<dynamic>> testPatchShorthand(@body dynamic body);

  @delete
  Future<Response<dynamic>> testDeleteShorthand();

  @head
  Future<Response<dynamic>> testHeadShorthand();

  @options
  Future<Response<dynamic>> testOptionsShorthand();

  @GET(path: '/{id}')
  Future<Response<dynamic>> testPathShorthand(@path String id);

  @GET(path: '/query')
  Future<Response<dynamic>> testQueryShorthand(@query String name);

  @GET(path: '/queryMap')
  Future<Response<dynamic>> testQueryMapShorthand(
    @queryMap Map<String, dynamic> map,
  );

  @GET(path: '/header')
  Future<Response<dynamic>> testHeaderShorthand(@header String testHeader);

  @POST(path: '/field')
  @formUrlEncoded
  Future<Response<dynamic>> testFieldShorthand(@field String data);

  @POST(path: '/fieldMap')
  @formUrlEncoded
  Future<Response<dynamic>> testFieldMapShorthand(
    @fieldMap Map<String, dynamic> data,
  );

  @POST(path: '/multipart')
  @multipart
  Future<Response<dynamic>> testPartShorthand(@part String data);

  @POST(path: '/partFile')
  @multipart
  Future<Response<dynamic>> testPartFileShorthand(@partFile List<int> data);

  @POST(path: '/partMap')
  @multipart
  Future<Response<dynamic>> testPartMapShorthand(@partMap List<PartValue> data);

  @POST(path: '/partFileMap')
  @multipart
  Future<Response<dynamic>> testPartFileMapShorthand(
    @partFileMap List<PartValueFile> data,
  );

  @GET(path: '/tag')
  Future<Response<dynamic>> testTagShorthand(@tag String myTag);
}

void main() {
  group('Annotation Instantiation Tests', () {
    test('Verb annotations expose their HTTP method', () {
      const Map<String, Method> annotations = {
        HttpMethod.Get: GET(),
        HttpMethod.Query: QUERY(),
        HttpMethod.Post: POST(),
        HttpMethod.Put: PUT(),
        HttpMethod.Delete: DELETE(),
        HttpMethod.Patch: PATCH(),
        HttpMethod.Head: HEAD(),
        HttpMethod.Options: OPTIONS(),
      };

      annotations.forEach(
        (method, annotation) => expect(annotation.method, method),
      );
    });

    test('Shorthand method annotations can be instantiated', () {
      expect(get, isA<GET>());
      expect(httpQuery, isA<QUERY>());
      expect(post, isA<POST>());
      expect(put, isA<PUT>());
      expect(patch, isA<PATCH>());
      expect(delete, isA<DELETE>());
      expect(head, isA<HEAD>());
      expect(options, isA<OPTIONS>());
    });

    test('Shorthand parameter annotations can be instantiated', () {
      expect(body, isA<Body>());
      expect(path, isA<Path>());
      expect(query, isA<Query>());
      expect(queryMap, isA<QueryMap>());
      expect(header, isA<Header>());
      expect(field, isA<Field>());
      expect(fieldMap, isA<FieldMap>());
      expect(part, isA<Part>());
      expect(partMap, isA<PartMap>());
      expect(partFile, isA<PartFile>());
      expect(partFileMap, isA<PartFileMap>());
      expect(tag, isA<Tag>());
    });

    test('Shorthand class/misc annotations can be instantiated', () {
      expect(chopperApi, isA<ChopperApi>());
      expect(multipart, isA<Multipart>());
      expect(formUrlEncoded, isA<FormUrlEncoded>());
      expect(factoryConverter, isA<FactoryConverter>());
    });

    // Test constructor argument passing for main annotations (GET used as example)
    // This also covers the base Method class constructor
    test('Method (GET) with all arguments', () {
      const annotation = GET(
        path: '/allArgs',
        optionalBody: false,
        headers: {'X-Full-Test': 'yes'},
        listFormat: ListFormat.indices,
        includeNullQueryVars: false,
        timeout: Duration(milliseconds: 500),
      );
      expect(annotation.path, '/allArgs');
      expect(annotation.optionalBody, false);
      expect(annotation.headers['X-Full-Test'], 'yes');
      expect(annotation.listFormat, ListFormat.indices);
      expect(annotation.includeNullQueryVars, false);
      expect(annotation.timeout, const Duration(milliseconds: 500));
    });

    test('Method (GET) with default arguments', () {
      const annotation = GET();
      expect(annotation.path, '');
      expect(annotation.optionalBody, true);
      expect(annotation.headers, const {});
      expect(annotation.listFormat, null);
      expect(annotation.includeNullQueryVars, null);
      expect(annotation.timeout, null);
    });

    test('QUERY with default arguments', () {
      const annotation = QUERY();
      expect(annotation.method, HttpMethod.Query);
      expect(annotation.path, '');
      expect(annotation.optionalBody, false);
      expect(annotation.headers, const {});
      expect(annotation.listFormat, null);
      expect(annotation.dateFormat, null);
      expect(annotation.includeNullQueryVars, null);
      expect(annotation.timeout, null);
    });

    test('QUERY with all arguments', () {
      const annotation = QUERY(
        path: '/search',
        optionalBody: true,
        headers: {'content-type': 'application/json'},
        listFormat: ListFormat.indices,
        dateFormat: DateFormat.date,
        includeNullQueryVars: true,
        timeout: Duration(seconds: 10),
      );
      expect(annotation.method, HttpMethod.Query);
      expect(annotation.path, '/search');
      expect(annotation.optionalBody, true);
      expect(annotation.headers, const {'content-type': 'application/json'});
      expect(annotation.listFormat, ListFormat.indices);
      expect(annotation.dateFormat, DateFormat.date);
      expect(annotation.includeNullQueryVars, true);
      expect(annotation.timeout, const Duration(seconds: 10));
    });

    test('Path with name', () {
      const p = Path('id');
      expect(p.name, 'id');
    });

    test('Query with name', () {
      const q = Query('name');
      expect(q.name, 'name');
    });

    test('Header with name', () {
      const h = Header('X-Custom-Header');
      expect(h.name, 'X-Custom-Header');
    });

    test('Field with name', () {
      const f = Field('dataField');
      expect(f.name, 'dataField');
    });

    test('Field with default name', () {
      const f = Field();
      expect(f.name, null);
    });

    test('Part with name', () {
      const p = Part('filePart');
      expect(p.name, 'filePart');
    });

    test('Part with default name', () {
      const p = Part();
      expect(p.name, null);
    });

    test('PartFile with name', () {
      const pf = PartFile('imageFile');
      expect(pf.name, 'imageFile');
    });

    test('PartFile with default name', () {
      const pf = PartFile();
      expect(pf.name, null);
    });

    test('FactoryConverter with request and response', () {
      FutureOr<Request> reqConv(Request r) => r;
      FutureOr<Response> resConv(Response r) => r;
      final fc = FactoryConverter(
        request: reqConv,
        response: resConv,
      ); // Changed to final
      expect(fc.request, reqConv);
      expect(fc.response, resConv);
    });
  });

  group('Generated services', () {
    late http.Request sent;
    late ChopperClient client;

    setUp(() {
      client = ChopperClient(
        baseUrl: Uri.parse('https://example.com'),
        services: [_$VerbAnnotationService(), _$ListFormatService()],
        client: MockClient((request) async {
          sent = request;
          return http.Response('', 200);
        }),
      );
    });

    tearDown(() => client.dispose());

    <String, Future<void> Function(VerbAnnotationService)>{
      'GET': (service) => service.testGet([1, 2]),
      'QUERY': (service) => service.testQuery([1, 2], 'content'),
      'POST': (service) => service.testPost([1, 2], 'content'),
      'PUT': (service) => service.testPut([1, 2], 'content'),
      'DELETE': (service) => service.testDelete([1, 2]),
      'PATCH': (service) => service.testPatch([1, 2], 'content'),
      'HEAD': (service) => service.testHead([1, 2]),
      'OPTIONS': (service) => service.testOptions([1, 2]),
    }.forEach((method, call) {
      final bool hasBody = const {
        'QUERY',
        'POST',
        'PUT',
        'PATCH',
      }.contains(method);

      test('$method sends its verb, list format and body', () async {
        await call(client.getService<VerbAnnotationService>());

        expect(sent.method, method);
        expect(
          sent.url.toString(),
          'https://example.com/verbs/${method.toLowerCase()}'
          '?ids%5B%5D=1&ids%5B%5D=2',
        );
        expect(sent.body, hasBody ? 'content' : isEmpty);
      });
    });

    <String, (Future<void> Function(ListFormatService), String)>{
      'default': ((service) => service.testDefault([1, 2]), 'ids=1&ids=2'),
      'repeat': ((service) => service.testRepeat([1, 2]), 'ids=1&ids=2'),
      'brackets': (
        (service) => service.testBrackets([1, 2]),
        'ids%5B%5D=1&ids%5B%5D=2',
      ),
      'indices': (
        (service) => service.testIndices([1, 2]),
        'ids%5B0%5D=1&ids%5B1%5D=2',
      ),
      'comma': ((service) => service.testComma([1, 2]), 'ids=1,2'),
    }.forEach((name, expectation) {
      final (call, query) = expectation;

      test('$name list format encodes list queries', () async {
        await call(client.getService<ListFormatService>());

        expect(sent.url.toString(), 'https://example.com/lists/$name?$query');
      });
    });
  });
}
