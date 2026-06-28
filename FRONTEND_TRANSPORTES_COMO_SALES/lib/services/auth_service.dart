import 'dart:convert' as convert;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:transportes/config/app_config.dart';
import 'package:transportes/models/usuario.dart';
import 'api_helper.dart';

class AuthService {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  Future<LoginResponse> login(String email, String password) async {
    final url = Uri.parse(AppConfig.login);

    final response = await http.post(
      url,
      headers: ApiHelper.headers,
      body: convert.jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    ApiHelper.validate(response, 'No se pudo iniciar sesión');

    final data = ApiHelper.decode(response);
    final loginResponse = LoginResponse.fromJson(data);

    final access = data['access'] ?? data['token'];
    final refresh = data['refresh'];

    if (access != null) {
      await _storage.write(key: 'access_token', value: access.toString());
    }

    if (refresh != null) {
      await _storage.write(key: 'refresh_token', value: refresh.toString());
    }

    return loginResponse;
  }

  static Future<String?> getAccessToken() async {
    return await _storage.read(key: 'access_token');
  }

  static Future<String?> getRefreshToken() async {
    return await _storage.read(key: 'refresh_token');
  }

  static Future<void> logout() async {
    await _storage.delete(key: 'access_token');
    await _storage.delete(key: 'refresh_token');
  }

  static Future<bool> isLoggedIn() async {
    final token = await getAccessToken();
    return token != null && token.isNotEmpty;
  }
}