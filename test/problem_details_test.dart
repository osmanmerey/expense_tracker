import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:expense_tracker/core/errors/app_exception.dart';
import 'package:expense_tracker/core/network/problem_details.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

void main() {
  test('parses problem details with errors and traceId', () {
    final body = jsonEncode({
      'type': 'https://httpstatuses.com/400',
      'title': 'One or more validation errors occurred.',
      'status': 400,
      'detail': 'Validation failed',
      'traceId': 'abc-123',
      'errors': {
        'Amount': ['Tutar en az 0,01 olmalidir.']
      }
    });

    final problem = ProblemDetails.tryParse(body)!;
    expect(problem.status, 400);
    expect(problem.traceId, 'abc-123');
    expect(problem.errors!['Amount']!.first, contains('0,01'));
  });

  test('maps 401 response to unauthorized user message from detail', () {
    final response = http.Response.bytes(
      utf8.encode(jsonEncode({
        'title': 'Unauthorized',
        'status': 401,
        'detail': 'E-posta veya sifre hatali.',
        'traceId': 't-1',
      })),
      401,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );

    final error = appExceptionFromResponse(response);
    expect(error.kind, AppErrorKind.unauthorized);
    expect(error.userMessage, contains('sifre'));
    expect(error.traceId, 't-1');
  });

  test('maps 500 to generic server message', () {
    final response = http.Response.bytes(
      utf8.encode(jsonEncode({
        'title': 'Internal Server Error',
        'status': 500,
        'detail': 'Beklenmeyen bir hata olustu.',
        'traceId': 't-2',
      })),
      500,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );

    final error = appExceptionFromResponse(response);
    expect(error.kind, AppErrorKind.serverError);
    expect(error.userMessage, contains('Sunucu'));
  });

  test('maps TimeoutException by type', () {
    final error = appExceptionFromError(
      TimeoutException('late', const Duration(seconds: 1)),
    );
    expect(error.kind, AppErrorKind.timeout);
    expect(error.cause, isA<TimeoutException>());
  });

  test('maps SocketException by type name', () {
    final error = appExceptionFromError(const SocketException('unreachable'));
    expect(error.kind, AppErrorKind.noConnection);
  });

  test('maps ClientException by type', () {
    final error = appExceptionFromError(
      http.ClientException('connection errored'),
    );
    expect(error.kind, AppErrorKind.noConnection);
  });

  test('maps HandshakeException by type name', () {
    final error = appExceptionFromError(
      const HandshakeException('bad cert'),
    );
    expect(error.kind, AppErrorKind.noConnection);
  });
}
