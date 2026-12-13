import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';

/// An error the user can read: server validation, auth or connection problems.
class ApiException implements Exception {
  ApiException(this.message, {this.statusCode, this.errors = const {}});

  final String message;
  final int? statusCode;
  final Map<String, List<String>> errors;

  bool get isUnauthorized => statusCode == 401;

  String? fieldError(String field) {
    final list = errors[field];
    return list == null || list.isEmpty ? null : list.first;
  }

  @override
  String toString() => message;
}

/// Thin JSON client for the `/api/v1` endpoints of the Laravel app.
class ApiClient {
  ApiClient({http.Client? httpClient}) : _http = httpClient ?? http.Client();

  final http.Client _http;
  static const Duration _timeout = Duration(seconds: 20);

  /// Sanctum bearer token of the signed-in student.
  String? token;

  /// Called when the server rejects the token (expired or revoked).
  void Function()? onUnauthorized;

  Future<dynamic> get(String path, {Map<String, Object?>? query}) => _send('GET', path, query: query);

  Future<dynamic> post(String path, [Map<String, Object?>? body]) => _send('POST', path, body: body);

  Future<dynamic> put(String path, [Map<String, Object?>? body]) => _send('PUT', path, body: body);

  Future<dynamic> delete(String path) => _send('DELETE', path);

  Uri uri(String path, [Map<String, Object?>? query]) {
    final params = <String, String>{};
    query?.forEach((key, value) {
      if (value != null && '$value'.isNotEmpty) params[key] = '$value';
    });
    final base = Uri.parse('${AppConfig.baseUrl}/api/v1$path');
    return params.isEmpty ? base : base.replace(queryParameters: params);
  }

  Future<dynamic> _send(String method, String path, {Map<String, Object?>? query, Map<String, Object?>? body}) async {
    final request = http.Request(method, uri(path, query))
      ..headers.addAll({
        'Accept': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      });
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }

    final http.Response response;
    try {
      response = await http.Response.fromStream(await _http.send(request).timeout(_timeout));
    } on TimeoutException {
      throw ApiException('Server javob bermadi. Birozdan so‘ng qayta urinib ko‘ring.');
    } catch (_) {
      throw ApiException('Server bilan aloqa yo‘q. Internet va server manzilini tekshiring.');
    }

    // Laravel sends JSON without a charset, so decode the bytes as UTF-8 ourselves.
    final text = utf8.decode(response.bodyBytes);
    dynamic decoded;
    if (text.isNotEmpty) {
      try {
        decoded = jsonDecode(text);
      } catch (_) {
        decoded = null;
      }
    }

    final status = response.statusCode;
    if (status >= 200 && status < 300) return decoded;

    final map = decoded is Map<String, dynamic> ? decoded : const <String, dynamic>{};
    final errors = <String, List<String>>{};
    final rawErrors = map['errors'];
    if (rawErrors is Map) {
      rawErrors.forEach((key, value) {
        if (value is List) errors['$key'] = value.map((e) => '$e').toList();
      });
    }
    final serverMessage = map['message'] is String ? map['message'] as String : null;

    final String message;
    if (status == 401) {
      onUnauthorized?.call();
      message = 'Sessiya tugadi. Qaytadan kiring.';
    } else if (status == 422) {
      message = errors.isNotEmpty ? errors.values.first.first : (serverMessage ?? 'Ma’lumotlarni tekshiring.');
    } else if (status == 403) {
      message = serverMessage == null || serverMessage.startsWith('This action')
          ? 'Bu amal uchun ruxsat yo‘q.'
          : serverMessage;
    } else if (status == 404) {
      message = 'Ma’lumot topilmadi.';
    } else if (status == 429) {
      message = 'Juda ko‘p urinish. Bir daqiqadan so‘ng qayta urinib ko‘ring.';
    } else if (status >= 500) {
      message = 'Serverda xatolik yuz berdi. Keyinroq urinib ko‘ring.';
    } else {
      message = serverMessage ?? 'Kutilmagan xatolik ($status).';
    }

    throw ApiException(message, statusCode: status, errors: errors);
  }
}
