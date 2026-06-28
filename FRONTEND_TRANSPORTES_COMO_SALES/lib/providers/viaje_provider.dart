import 'package:flutter/material.dart';
import 'package:transportes/models/asiento.dart';
import 'package:transportes/models/reserva.dart';
import 'package:transportes/models/viaje.dart';
import 'package:transportes/services/viaje_service.dart';

class ViajeProvider extends ChangeNotifier {
  List<Viaje> viajes = [];
  List<Viaje> resultados = [];
  List<Asiento> asientos = [];
  Viaje? viajeSeleccionado;
  bool loading = false;
  String error = '';

  final ViajeService viajeService = ViajeService();

  Future<void> loadAll() async {
    loading = true;
    error = '';
    notifyListeners();
    try {
      viajes = await viajeService.all();
    } catch (e) {
      error = e.toString();
    }
    loading = false;
    notifyListeners();
  }

  Future<void> buscar(String origen, String destino, String fecha) async {
    loading = true;
    error = '';
    notifyListeners();
    try {
      resultados = await viajeService.buscar(origen: origen, destino: destino, fecha: fecha);
    } catch (e) {
      error = e.toString();
      resultados = [];
    }
    loading = false;
    notifyListeners();
  }

  Future<void> loadAsientos(int viajeId) async {
    loading = true;
    error = '';
    notifyListeners();
    try {
      final response = await viajeService.asientos(viajeId);
      viajeSeleccionado = response.viaje;
      asientos = response.asientos;
    } catch (e) {
      error = e.toString();
      asientos = [];
    }
    loading = false;
    notifyListeners();
  }

  Future<SeleccionAsientoResponse> seleccionarAsiento(int viajeId, int asientoId) async {
    return await viajeService.seleccionarAsiento(viajeId, asientoId);
  }

  Future<void> save(Viaje viaje) async {
    await viajeService.save(viaje);
    await loadAll();
  }

  Future<void> edit(int id, Viaje viaje) async {
    await viajeService.edit(id, viaje);
    await loadAll();
  }

  Viaje getById(int id) => viajes.firstWhere((v) => v.id == id);

  Future<void> delete(int id) async {
    await viajeService.delete(id);
    await loadAll();
  }
}
