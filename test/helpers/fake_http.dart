import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// Decides the answer to a request: (status code, JSON body).
typedef FakeHandler = (int, Object?) Function(RequestOptions options);

/// Replaces the network of a Dio instance, so tests never go online.
class FakeHttpAdapter implements HttpClientAdapter {
  FakeHttpAdapter(this.handler);

  final FakeHandler handler;

  /// Every request the code under test made, in order.
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final (status, body) = handler(options);
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

/// A real Dio that talks to [handler] instead of the internet.
({Dio dio, FakeHttpAdapter adapter}) fakeDio(FakeHandler handler) {
  final adapter = FakeHttpAdapter(handler);
  final dio = Dio(BaseOptions(baseUrl: 'https://test.local'))
    ..httpClientAdapter = adapter;
  return (dio: dio, adapter: adapter);
}
