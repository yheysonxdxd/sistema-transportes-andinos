import 'parsers.dart';

class Asiento {
  final int id;
  final String codigo;
  final int piso;
  final int fila;
  final int columna;
  final String tipo;
  final String estado;
  final String expiraEn;

  Asiento({
    required this.id,
    required this.codigo,
    required this.piso,
    required this.fila,
    required this.columna,
    required this.tipo,
    required this.estado,
    required this.expiraEn,
  });

  factory Asiento.fromJson(Map<String, dynamic> json) {
    return Asiento(
      id: intValue(json['id']),
      codigo: stringValue(json['codigo']),
      piso: intValue(json['piso']),
      fila: intValue(json['fila']),
      columna: intValue(json['columna']),
      tipo: stringValue(json['tipo']),
      estado: stringValue(json['estado']),
      expiraEn: stringValue(json['expira_en']),
    );
  }

  bool get disponible => estado == 'disponible' || estado == 'liberado';
}
