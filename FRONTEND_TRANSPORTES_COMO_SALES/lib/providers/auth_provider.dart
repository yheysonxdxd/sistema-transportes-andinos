import 'package:flutter/material.dart';
import 'package:transportes/models/usuario.dart';
import 'package:transportes/services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  Usuario? usuario;
  String token = '';
  bool loading = false;
  String error = '';

  final AuthService authService = AuthService();

  Future<bool> login(String email, String password) async {
    loading = true;
    error = '';
    notifyListeners();

    try {
      final response = await authService.login(email, password);
      usuario = response.usuario;
      token = response.token;
      loading = false;
      notifyListeners();
      return true;
    } catch (e) {
      error = e.toString();
      loading = false;
      notifyListeners();
      return false;
    }
  }

  void logout() {
    usuario = null;
    token = '';
    notifyListeners();
  }
}
