import 'dart:convert' as convert;
import 'package:http/http.dart' as http;
import 'package:transportes/config/app_config.dart';
import 'package:transportes/models/reserva.dart';
import 'package:transportes/models/viaje.dart';
import 'api_helper.dart';

class ViajeService {
  Future<List<Viaje>> all() async {
    final response = await http.get(
      Uri.parse(AppConfig.viajesAdmin),
      headers: await ApiHelper.authHeaders(),
    );

    return ApiHelper.decodeList(response)
        .map((e) => Viaje.fromJson(e))
        .toList();
  }

  Future<List<Viaje>> buscar({
    String? origen,
    String? destino,
    String? fecha,
  }) async {
    final uri = Uri.parse(AppConfig.viajesDisponibles).replace(
      queryParameters: {
        if (origen != null && origen.trim().isNotEmpty)
          'origen': origen.trim(),
        if (destino != null && destino.trim().isNotEmpty)
          'destino': destino.trim(),
        if (fecha != null && fecha.trim().isNotEmpty)
          'fecha': fecha.trim(),
      },
    );

    final response = await http.get(
      uri,
      headers: await ApiHelper.authHeaders(),
    );

    return ApiHelper.decodeList(response)
        .map((e) => Viaje.fromJson(e))
        .toList();
  }

  Future<AsientosViajeResponse> asientos(int viajeId) async {
    final response = await http.get(
      Uri.parse('${AppConfig.baseUrl}/api/asientos/$viajeId/'),
      headers: await ApiHelper.authHeaders(),
    );

    ApiHelper.validate(response, 'Error al cargar asientos');
    return AsientosViajeResponse.fromJson(ApiHelper.decode(response));
  }

  Future<SeleccionAsientoResponse> seleccionarAsiento(
      int viajeId,
      int asientoId,
      ) async {
    final response = await http.post(
      Uri.parse('${AppConfig.baseUrl}/api/asientos/seleccionar/'),
      headers: await ApiHelper.authHeaders(),
      body: convert.jsonEncode({
        'viaje_id': viajeId,
        'asiento_id': asientoId,
      }),
    );

    ApiHelper.validate(response, 'No se pudo seleccionar el asiento');
    return SeleccionAsientoResponse.fromJson(ApiHelper.decode(response));
  }

  Future<void> save(Viaje viaje) async {
    final response = await http.post(
      Uri.parse(AppConfig.viajesAdmin),
      headers: await ApiHelper.authHeaders(),
      body: convert.jsonEncode(viaje.toJson()),
    );

    ApiHelper.validate(response, 'Error al guardar viaje');
  }

  Future<void> edit(int id, Viaje viaje) async {
    final response = await http.put(
      Uri.parse('${AppConfig.viajesAdmin}$id/'),
      headers: await ApiHelper.authHeaders(),
      body: convert.jsonEncode(viaje.toJson()),
    );

    ApiHelper.validate(response, 'Error al editar viaje');
  }

  Future<void> delete(int id) async {
    final response = await http.delete(
      Uri.parse('${AppConfig.viajesAdmin}$id/'),
      headers: await ApiHelper.authHeaders(),
    );

    ApiHelper.validate(response, 'Error al eliminar viaje');
  }
}