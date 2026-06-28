import 'package:flutter/material.dart';
import 'package:transportes/database/database_helper.dart';
import 'package:transportes/models/pago.dart';
import 'package:transportes/services/pago_service.dart';

class PagoProvider extends ChangeNotifier {
  List<Pago> pagos = [];
  List<Map<String, dynamic>> historial = [];
  bool loading = false;
  String error = '';

  final PagoService pagoService = PagoService();

  Future<void> loadAll() async {
    loading = true;
    error = '';
    notifyListeners();
    try {
      pagos = await pagoService.all();
      historial = await DatabaseHelper.instance.listarHistorial();
    } catch (e) {
      error = e.toString();
    }
    loading = false;
    notifyListeners();
  }

  Future<Pago> procesar(PagoRequest request, Map<String, dynamic> historialRow) async {
    final pago = await pagoService.procesarPago(request);
    historialRow['pago_id'] = pago.id;
    historialRow['reserva_id'] = pago.reservaId;
    historialRow['estado'] = pago.estado;
    historialRow['creado_en'] = DateTime.now().toIso8601String();
    await DatabaseHelper.instance.insertarHistorial(historialRow);
    await loadAll();
    return pago;
  }

  Future<void> delete(int id) async {
    await pagoService.delete(id);
    await loadAll();
  }

  Future<void> limpiarHistorial() async {
    await DatabaseHelper.instance.limpiarHistorial();
    await loadAll();
  }
}
