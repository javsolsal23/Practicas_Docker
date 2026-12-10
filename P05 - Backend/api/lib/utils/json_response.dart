import 'dart:convert';

import 'package:shelf/shelf.dart';

Response jsonResponse(
  Object? data, {
  int statusCode = 200,
  Map<String, String> headers = const {},
}) {
  return Response(
    statusCode,
    body: jsonEncode(data),
    headers: {
      'content-type': 'application/json; charset=utf-8',
      ...headers,
    },
  );
}