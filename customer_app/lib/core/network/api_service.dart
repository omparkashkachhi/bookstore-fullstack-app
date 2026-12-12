import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../app/app_config.dart';
import '../constants/app_strings.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  ApiException(this.message, [this.statusCode]);
  @override
  String toString() => message;
}

/// Single place that talks to the Node.js REST API.
class ApiService {
  ApiService._();
  static final ApiService instance = ApiService._();

  String? token;

  /// Called when a request made with a token comes back 401 (expired session).
  void Function()? onUnauthorized;

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

  Uri _uri(String path, [Map<String, dynamic>? query]) {
    final params = <String, String>{};
    query?.forEach((k, v) {
      if (v != null && '$v'.isNotEmpty) params[k] = '$v';
    });
    return Uri.parse('${AppConfig.baseUrl}$path').replace(queryParameters: params.isEmpty ? null : params);
  }

  Future<Map<String, dynamic>> get(String path, {Map<String, dynamic>? query}) =>
      _send(() => http.get(_uri(path, query), headers: _headers));

  Future<Map<String, dynamic>> post(String path, [Map<String, dynamic>? body]) =>
      _send(() => http.post(_uri(path), headers: _headers, body: jsonEncode(body ?? {})));

  Future<Map<String, dynamic>> put(String path, [Map<String, dynamic>? body]) =>
      _send(() => http.put(_uri(path), headers: _headers, body: jsonEncode(body ?? {})));

  Future<Map<String, dynamic>> delete(String path) =>
      _send(() => http.delete(_uri(path), headers: _headers));

  Future<Map<String, dynamic>> _send(Future<http.Response> Function() request) async {
    try {
      final res = await request().timeout(AppConfig.timeout);
      Map<String, dynamic> data = {};
      if (res.body.isNotEmpty) {
        final decoded = jsonDecode(res.body);
        if (decoded is Map<String, dynamic>) data = decoded;
      }
      if (res.statusCode >= 200 && res.statusCode < 300) return data;

      if (res.statusCode == 401 && token != null) {
        token = null;
        onUnauthorized?.call();
      }
      throw ApiException(data['message']?.toString() ?? 'Request failed (${res.statusCode})', res.statusCode);
    } on ApiException {
      rethrow;
    } on SocketException {
      throw ApiException(AppStrings.noInternet);
    } on TimeoutException {
      throw ApiException('The server took too long to respond. Please try again.');
    } on FormatException {
      throw ApiException('Unexpected response from the server.');
    } on http.ClientException {
      throw ApiException(AppStrings.noInternet);
    }
  }
}
