import 'asiento.dart';
import 'bus.dart';
import 'parsers.dart';
import 'ruta.dart';

class Viaje {
  final int id;
  final int rutaId;
  final int busId;
  final Ruta? ruta;
  final Bus? bus;
  final String fechaSalida;
  final String fechaLlegada;
  final String estado;
  final int asientosDisponibles;

  Viaje({
    required this.id,
    required this.rutaId,
    required this.busId,
    required this.ruta,
    required this.bus,
    required this.fechaSalida,
    required this.fechaLlegada,
    required this.estado,
    required this.asientosDisponibles,
  });

  factory Viaje.fromJson(Map<String, dynamic> json) {
    return Viaje(
      id: intValue(json['id']),
      rutaId: intValue(json['ruta_id'] ?? json['ruta']),
      busId: intValue(json['bus_id'] ?? json['bus']),
      ruta: json['ruta'] is Map<String, dynamic> ? Ruta.fromJson(json['ruta']) : null,
      bus: json['bus'] is Map<String, dynamic> ? Bus.fromJson(json['bus']) : null,
      fechaSalida: stringValue(json['fecha_salida']),
      fechaLlegada: stringValue(json['fecha_llegada']),
      estado: stringValue(json['estado']),
      asientosDisponibles: intValue(json['asientos_disponibles']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ruta': rutaId,
      'bus': busId,
      'fecha_salida': fechaSalida,
      'fecha_llegada': fechaLlegada,
      'estado': estado,
    };
  }

  String get tituloRuta {
    if (ruta == null) return 'Ruta #$rutaId';
    return ruta!.nombreCompleto;
  }

  double get precioBase => ruta?.precioBase() ?? 0;
}

class AsientosViajeResponse {
  final Viaje viaje;
  final List<Asiento> asientos;

  AsientosViajeResponse({required this.viaje, required this.asientos});

  factory AsientosViajeResponse.fromJson(Map<String, dynamic> json) {
    final list = json['asientos'] is List ? json['asientos'] as List : [];
    return AsientosViajeResponse(
      viaje: Viaje.fromJson(json['viaje'] ?? {}),
      asientos: list.map((e) => Asiento.fromJson(e)).toList(),
    );
  }
}
