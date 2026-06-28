import 'dart:convert' as convert;
import 'package:http/http.dart' as http;
import 'package:transportes/config/app_config.dart';
import 'package:transportes/models/bus.dart';
import 'api_helper.dart';

class BusService {
  Future<List<Bus>> all() async {
    final response = await http.get(
      Uri.parse(AppConfig.busesAdmin),
      headers: await ApiHelper.authHeaders(),
    );

    return ApiHelper.decodeList(response)
        .map((e) => Bus.fromJson(e))
        .toList();
  }

  Future<Bus> getById(int id) async {
    final response = await http.get(
      Uri.parse('${AppConfig.busesAdmin}$id/'),
      headers: await ApiHelper.authHeaders(),
    );

    ApiHelper.validate(response, 'Error al cargar bus');
    return Bus.fromJson(ApiHelper.decode(response));
  }

  Future<void> save(Bus bus) async {
    final response = await http.post(
      Uri.parse(AppConfig.busesAdmin),
      headers: await ApiHelper.authHeaders(),
      body: convert.jsonEncode(bus.toJson()),
    );

    ApiHelper.validate(response, 'Error al guardar bus');
  }

  Future<void> edit(int id, Bus bus) async {
    final response = await http.put(
      Uri.parse('${AppConfig.busesAdmin}$id/'),
      headers: await ApiHelper.authHeaders(),
      body: convert.jsonEncode(bus.toJson()),
    );

    ApiHelper.validate(response, 'Error al editar bus');
  }

  Future<void> delete(int id) async {
    final response = await http.delete(
      Uri.parse('${AppConfig.busesAdmin}$id/'),
      headers: await ApiHelper.authHeaders(),
    );

    ApiHelper.validate(response, 'Error al eliminar bus');
  }
}