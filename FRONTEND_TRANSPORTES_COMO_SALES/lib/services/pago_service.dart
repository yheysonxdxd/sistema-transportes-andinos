import 'dart:convert' as convert;
import 'package:http/http.dart' as http;
import 'package:transportes/config/app_config.dart';
import 'package:transportes/models/pago.dart';
import 'api_helper.dart';

class PagoService {
  Future<List<Pago>> all() async {
    final response = await http.get(
      Uri.parse(AppConfig.pagosAdmin),
      headers: await ApiHelper.authHeaders(),
    );

    return ApiHelper.decodeList(response)
        .map((e) => Pago.fromJson(e))
        .toList();
  }

  Future<Pago> procesarPago(PagoRequest pago) async {
    final response = await http.post(
      Uri.parse(AppConfig.pagos),
      headers: await ApiHelper.authHeaders(),
      body: convert.jsonEncode(pago.toJson()),
    );

    ApiHelper.validate(response, 'Error al procesar pago');
    return Pago.fromJson(ApiHelper.decode(response));
  }

  Future<Map<String, dynamic>> procesarPagoMultiple({
    required List<int> reservaIds,
    required String metodo,
    required Map<String, dynamic> datosPasajero,
  }) async {
    final String urlMultiple = AppConfig.pagos.endsWith('/')
        ? '${AppConfig.pagos}multiple/'
        : '${AppConfig.pagos}/multiple/';

    final response = await http.post(
      Uri.parse(urlMultiple),
      headers: await ApiHelper.authHeaders(),
      body: convert.jsonEncode({
        'reserva_ids': reservaIds,
        'metodo': metodo,
        'datos_pasajero': datosPasajero,
      }),
    );

    ApiHelper.validate(response, 'Error al procesar compra multiple');

    return Map<String, dynamic>.from(ApiHelper.decode(response));
  }

  Future<void> delete(int id) async {
    final response = await http.delete(
      Uri.parse('${AppConfig.pagosAdmin}$id/'),
      headers: await ApiHelper.authHeaders(),
    );

    ApiHelper.validate(response, 'Error al eliminar pago');
  }
}