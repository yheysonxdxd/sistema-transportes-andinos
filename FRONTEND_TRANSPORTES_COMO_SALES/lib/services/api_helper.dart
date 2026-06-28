import 'dart:convert' as convert;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:transportes/models/parsers.dart';

class ApiHelper {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  // Headers normales: se usan para login, porque todavía no hay token
  static Map<String, String> get headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // Headers con JWT: se usan después del login
  static Future<Map<String, String>> authHeaders() async {
    final token = await _storage.read(key: 'access_token');

    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null && token.isNotEmpty)
        'Authorization': 'Bearer $token',
    };
  }

  static dynamic decode(http.Response response) {
    if (response.body.isEmpty) return null;
    return convert.jsonDecode(convert.utf8.decode(response.bodyBytes));
  }

  static void validate(http.Response response, String message) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      String detail = '';

      try {
        final body = decode(response);

        if (body is Map && body['message'] != null) {
          detail = ': ${body['message']}';
        }

        if (body is Map && body['detail'] != null) {
          detail = ': ${body['detail']}';
        }
      } catch (_) {}

      throw Exception('$message$detail');
    }
  }

  static List<dynamic> decodeList(http.Response response) {
    validate(response, 'Error al cargar datos');
    return listFromResponse(decode(response));
  }
}