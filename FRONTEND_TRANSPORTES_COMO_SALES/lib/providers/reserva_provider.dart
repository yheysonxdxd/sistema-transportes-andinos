import 'package:flutter/material.dart';
import 'package:transportes/models/reserva.dart';
import 'package:transportes/services/reserva_service.dart';

class ReservaProvider extends ChangeNotifier {
  List<Reserva> reservas = [];
  bool loading = false;
  String error = '';

  final ReservaService reservaService = ReservaService();

  Future<void> loadAll() async {
    loading = true;
    error = '';
    notifyListeners();
    try {
      reservas = await reservaService.all();
    } catch (e) {
      error = e.toString();
    }
    loading = false;
    notifyListeners();
  }

  Future<void> delete(int id) async {
    await reservaService.delete(id);
    await loadAll();
  }
}
