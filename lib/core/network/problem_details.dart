import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../errors/app_exception.dart';

class ProblemDetails {
  final String? type;
  final String? title;
  final int? status;
  final String? detail;
  final String? traceId;
  final Map<String, List<String>>? errors;
  final int? retryAfterSeconds;

  const ProblemDetails({
    this.type,
    this.title,
    this.status,
    this.detail,
    this.traceId,
    this.errors,
    this.retryAfterSeconds,
  });

  static ProblemDetails? tryParse(String body) {
    if (body.trim().isEmpty) return null;
    try {
      final json = jsonDecode(body);
      if (json is! Map<String, dynamic>) return null;

      Map<String, List<String>>? errors;
      final rawErrors = json['errors'];
      if (rawErrors is Map) {
        errors = rawErrors.map((key, value) {
          if (value is List) {
            return MapEntry(
              key.toString(),
              value.map((e) => e.toString()).toList(),
            );
          }
          return MapEntry(key.toString(), [value.toString()]);
        });
      }

      return ProblemDetails(
        type: json['type'] as String?,
        title: json['title'] as String?,
        status: json['status'] is int
            ? json['status'] as int
            : int.tryParse('${json['status']}'),
        detail: json['detail'] as String?,
        traceId: json['traceId'] as String? ??
            (json['extensions'] is Map
                ? (json['extensions'] as Map)['traceId'] as String?
                : null),
        errors: errors,
        retryAfterSeconds: json['retryAfterSeconds'] is int
            ? json['retryAfterSeconds'] as int
            : int.tryParse('${json['retryAfterSeconds']}'),
      );
    } catch (_) {
      return null;
    }
  }
}

AppException appExceptionFromResponse(http.Response response) {
  final problem = ProblemDetails.tryParse(response.body);
  final status = problem?.status ?? response.statusCode;
  final kind = _kindForStatus(status);
  final userMessage = _userMessage(kind, problem);

  return AppException(
    kind: kind,
    userMessage: userMessage,
    statusCode: status,
    traceId: problem?.traceId,
    fieldErrors: problem?.errors,
  );
}

AppException appExceptionFromError(Object error) {
  if (error is AppException) return error;

  // Prefer concrete types — message text varies by platform/package version.
  if (error is TimeoutException) {
    return AppException(
      kind: AppErrorKind.timeout,
      userMessage:
          'İstek zaman aşımına uğradı. İnternet bağlantınızı kontrol edip tekrar deneyin.',
      cause: error,
    );
  }

  if (error is http.ClientException) {
    return AppException(
      kind: AppErrorKind.noConnection,
      userMessage:
          'Bağlantı kurulamadı. İnternetinizi kontrol edip tekrar deneyin.',
      cause: error,
    );
  }

  // SocketException / HandshakeException live in dart:io — match by type name
  // so this file stays web-safe without importing dart:io.
  final typeName = error.runtimeType.toString();
  if (typeName.contains('SocketException') ||
      typeName.contains('HandshakeException')) {
    return AppException(
      kind: AppErrorKind.noConnection,
      userMessage:
          'Bağlantı kurulamadı. İnternetinizi kontrol edip tekrar deneyin.',
      cause: error,
    );
  }

  // Last-resort text fallback (should rarely hit).
  final text = error.toString().toLowerCase();
  if (text.contains('timeout')) {
    return AppException(
      kind: AppErrorKind.timeout,
      userMessage:
          'İstek zaman aşımına uğradı. İnternet bağlantınızı kontrol edip tekrar deneyin.',
      cause: error,
    );
  }
  if (text.contains('socket') ||
      text.contains('failed host lookup') ||
      text.contains('connection refused') ||
      text.contains('network is unreachable') ||
      text.contains('connection errored')) {
    return AppException(
      kind: AppErrorKind.noConnection,
      userMessage:
          'Bağlantı kurulamadı. İnternetinizi kontrol edip tekrar deneyin.',
      cause: error,
    );
  }

  return AppException(
    kind: AppErrorKind.unknown,
    userMessage: 'Beklenmeyen bir hata oluştu. Lütfen tekrar deneyin.',
    cause: error,
  );
}

AppErrorKind _kindForStatus(int status) {
  if (status == 400) return AppErrorKind.validation;
  if (status == 401) return AppErrorKind.unauthorized;
  if (status == 404) return AppErrorKind.notFound;
  if (status == 409) return AppErrorKind.conflict;
  if (status == 429) return AppErrorKind.tooManyRequests;
  if (status == 503) return AppErrorKind.serverUnavailable;
  if (status >= 500) return AppErrorKind.serverError;
  if (status >= 400) return AppErrorKind.unknown;
  return AppErrorKind.unknown;
}

String _userMessage(AppErrorKind kind, ProblemDetails? problem) {
  final detail = problem?.detail?.trim();
  final useApiDetail = detail != null &&
      detail.isNotEmpty &&
      (kind == AppErrorKind.validation ||
          kind == AppErrorKind.unauthorized ||
          kind == AppErrorKind.notFound ||
          kind == AppErrorKind.conflict ||
          kind == AppErrorKind.tooManyRequests);

  if (useApiDetail) {
    if (kind == AppErrorKind.validation &&
        problem?.errors != null &&
        problem!.errors!.isNotEmpty) {
      final first = problem.errors!.values.first;
      if (first.isNotEmpty) return first.first;
    }
    return detail!;
  }

  switch (kind) {
    case AppErrorKind.validation:
      return 'Girdiğiniz bilgileri kontrol edin.';
    case AppErrorKind.unauthorized:
      return 'Oturumunuz sona erdi. Lütfen tekrar giriş yapın.';
    case AppErrorKind.notFound:
      return 'Kayıt bulunamadı.';
    case AppErrorKind.conflict:
      return 'Bu e-posta adresi zaten kullanılıyor.';
    case AppErrorKind.tooManyRequests:
      final retry = problem?.retryAfterSeconds;
      if (retry != null) {
        return 'Çok fazla deneme yaptınız. Lütfen $retry saniye sonra tekrar deneyin.';
      }
      return 'Çok fazla deneme yaptınız. Lütfen bir süre sonra tekrar deneyin.';
    case AppErrorKind.serverUnavailable:
    case AppErrorKind.serverError:
      return 'Sunucu şu an yanıt veremiyor. Lütfen tekrar deneyin.';
    case AppErrorKind.noConnection:
      return 'Bağlantı kurulamadı. İnternetinizi kontrol edip tekrar deneyin.';
    case AppErrorKind.timeout:
      return 'İstek zaman aşımına uğradı. İnternet bağlantınızı kontrol edip tekrar deneyin.';
    case AppErrorKind.unknown:
      return 'Beklenmeyen bir hata oluştu. Lütfen tekrar deneyin.';
  }
}
