import 'asiento.dart';
import 'parsers.dart';
import 'viaje.dart';

class Reserva {
  final int id;
  final int viajeId;
  final int asientoId;
  final Viaje? viaje;
  final Asiento? asiento;
  final String pasajeroNombre;
  final String pasajeroDni;
  final String pasajeroEmail;
  final String pasajeroTelefono;
  final String estado;
  final String expiraEn;

  Reserva({
    required this.id,
    required this.viajeId,
    required this.asientoId,
    required this.viaje,
    required this.asiento,
    required this.pasajeroNombre,
    required this.pasajeroDni,
    required this.pasajeroEmail,
    required this.pasajeroTelefono,
    required this.estado,
    required this.expiraEn,
  });

  factory Reserva.fromJson(Map<String, dynamic> json) {
    return Reserva(
      id: intValue(json['id'] ?? json['reserva_id']),
      viajeId: intValue(json['viaje'] is int ? json['viaje'] : null),
      asientoId: intValue(json['asiento'] is int ? json['asiento'] : null),
      viaje: json['viaje'] is Map<String, dynamic> ? Viaje.fromJson(json['viaje']) : null,
      asiento: json['asiento'] is Map<String, dynamic> ? Asiento.fromJson(json['asiento']) : null,
      pasajeroNombre: stringValue(json['pasajero_nombre']),
      pasajeroDni: stringValue(json['pasajero_dni']),
      pasajeroEmail: stringValue(json['pasajero_email']),
      pasajeroTelefono: stringValue(json['pasajero_telefono']),
      estado: stringValue(json['estado']),
      expiraEn: stringValue(json['expira_en']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'viaje': viajeId,
      'asiento': asientoId,
      'pasajero_nombre': pasajeroNombre,
      'pasajero_dni': pasajeroDni,
      'pasajero_email': pasajeroEmail,
      'pasajero_telefono': pasajeroTelefono,
      'estado': estado,
      'expira_en': expiraEn,
    };
  }
}

class SeleccionAsientoResponse {
  final int reservaId;
  final String expiraEn;

  SeleccionAsientoResponse({required this.reservaId, required this.expiraEn});

  factory SeleccionAsientoResponse.fromJson(Map<String, dynamic> json) {
    return SeleccionAsientoResponse(
      reservaId: intValue(json['reserva_id']),
      expiraEn: stringValue(json['expira_en']),
    );
  }
}
