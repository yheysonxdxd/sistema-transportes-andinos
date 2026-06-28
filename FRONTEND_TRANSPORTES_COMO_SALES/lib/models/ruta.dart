import 'parsers.dart';

class Tarifa {
  final int id;
  final int ruta;
  final String tipoAsiento;
  final double precio;

  Tarifa({
    required this.id,
    required this.ruta,
    required this.tipoAsiento,
    required this.precio,
  });

  factory Tarifa.fromJson(Map<String, dynamic> json) {
    return Tarifa(
      id: intValue(json['id']),
      ruta: intValue(json['ruta']),
      tipoAsiento: stringValue(json['tipo_asiento']),
      precio: doubleValue(json['precio']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ruta': ruta,
      'tipo_asiento': tipoAsiento,
      'precio': precio,
    };
  }
}

class Ruta {
  final int id;
  final String nombre;
  final String origen;
  final String destino;
  final double distanciaKm;
  final double duracionHoras;
  final bool activo;
  final List<Tarifa> tarifas;

  Ruta({
    required this.id,
    required this.nombre,
    required this.origen,
    required this.destino,
    required this.distanciaKm,
    required this.duracionHoras,
    required this.activo,
    this.tarifas = const [],
  });

  factory Ruta.fromJson(Map<String, dynamic> json) {
    final tarifasJson = json['tarifas'];
    return Ruta(
      id: intValue(json['id']),
      nombre: stringValue(json['nombre']),
      origen: stringValue(json['origen']),
      destino: stringValue(json['destino']),
      distanciaKm: doubleValue(json['distancia_km']),
      duracionHoras: doubleValue(json['duracion_horas']),
      activo: boolValue(json['activo']),
      tarifas: tarifasJson is List
          ? tarifasJson.map((e) => Tarifa.fromJson(e)).toList()
          : const [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nombre': nombre,
      'origen': origen,
      'destino': destino,
      'distancia_km': distanciaKm,
      'duracion_horas': duracionHoras,
      'activo': activo,
    };
  }

  String get nombreCompleto => '$origen → $destino';

  double precioBase() {
    if (tarifas.isEmpty) return 0;
    return tarifas.first.precio;
  }
}
