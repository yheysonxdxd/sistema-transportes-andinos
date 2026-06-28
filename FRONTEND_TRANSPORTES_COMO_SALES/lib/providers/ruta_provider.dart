import 'package:flutter/material.dart';
import 'package:transportes/models/ruta.dart';
import 'package:transportes/services/ruta_service.dart';

class RutaProvider extends ChangeNotifier {
  List<Ruta> rutas = [];
  bool loading = false;
  String error = '';

  final RutaService rutaService = RutaService();

  Future<void> loadAll() async {
    loading = true;
    error = '';
    notifyListeners();
    try {
      rutas = await rutaService.all();
    } catch (e) {
      error = e.toString();
    }
    loading = false;
    notifyListeners();
  }

  Future<void> save(Ruta ruta) async {
    await rutaService.save(ruta);
    await loadAll();
  }

  Future<void> edit(int id, Ruta ruta) async {
    await rutaService.edit(id, ruta);
    await loadAll();
  }

  Ruta getById(int id) => rutas.firstWhere((r) => r.id == id);

  Future<void> delete(int id) async {
    await rutaService.delete(id);
    await loadAll();
  }
}
