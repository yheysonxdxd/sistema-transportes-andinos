import 'dart:convert' as convert;
import 'package:http/http.dart' as http;
import 'package:transportes/config/app_config.dart';
import 'package:transportes/models/ruta.dart';
import 'api_helper.dart';

class RutaService {
  Future<List<Ruta>> all() async {
    final response = await http.get(
      Uri.parse(AppConfig.rutasAdmin),
      headers: await ApiHelper.authHeaders(),
    );

    return ApiHelper.decodeList(response)
        .map((e) => Ruta.fromJson(e))
        .toList();
  }

  Future<Ruta> getById(int id) async {
    final response = await http.get(
      Uri.parse('${AppConfig.rutasAdmin}$id/'),
      headers: await ApiHelper.authHeaders(),
    );

    ApiHelper.validate(response, 'Error al cargar ruta');
    return Ruta.fromJson(ApiHelper.decode(response));
  }

  Future<void> save(Ruta ruta) async {
    final response = await http.post(
      Uri.parse(AppConfig.rutasAdmin),
      headers: await ApiHelper.authHeaders(),
      body: convert.jsonEncode(ruta.toJson()),
    );

    ApiHelper.validate(response, 'Error al guardar ruta');
  }

  Future<void> edit(int id, Ruta ruta) async {
    final response = await http.put(
      Uri.parse('${AppConfig.rutasAdmin}$id/'),
      headers: await ApiHelper.authHeaders(),
      body: convert.jsonEncode(ruta.toJson()),
    );

    ApiHelper.validate(response, 'Error al editar ruta');
  }

  Future<void> delete(int id) async {
    final response = await http.delete(
      Uri.parse('${AppConfig.rutasAdmin}$id/'),
      headers: await ApiHelper.authHeaders(),
    );

    ApiHelper.validate(response, 'Error al eliminar ruta');
  }
}