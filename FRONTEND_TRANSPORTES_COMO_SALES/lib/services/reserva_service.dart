import 'package:http/http.dart' as http;
import 'package:transportes/config/app_config.dart';
import 'package:transportes/models/reserva.dart';
import 'api_helper.dart';

class ReservaService {
  Future<List<Reserva>> all() async {
    final response = await http.get(
      Uri.parse(AppConfig.reservasAdmin),
      headers: await ApiHelper.authHeaders(),
    );

    return ApiHelper.decodeList(response)
        .map((e) => Reserva.fromJson(e))
        .toList();
  }

  Future<void> delete(int id) async {
    final response = await http.delete(
      Uri.parse('${AppConfig.reservasAdmin}$id/'),
      headers: await ApiHelper.authHeaders(),
    );

    ApiHelper.validate(response, 'Error al eliminar reserva');
  }
}