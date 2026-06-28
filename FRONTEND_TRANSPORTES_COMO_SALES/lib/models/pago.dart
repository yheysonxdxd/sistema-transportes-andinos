import 'parsers.dart';
import 'reserva.dart';

class Pago {
  final int id;
  final int reservaId;
  final Reserva? reserva;
  final String metodo;
  final double monto;
  final String estado;
  final String codigoOperacion;
  final String creadoEn;

  Pago({
    required this.id,
    required this.reservaId,
    required this.reserva,
    required this.metodo,
    required this.monto,
    required this.estado,
    required this.codigoOperacion,
    required this.creadoEn,
  });

  factory Pago.fromJson(Map<String, dynamic> json) {
    return Pago(
      id: intValue(json['id'] ?? json['pago_id']),
      reservaId: intValue(json['reserva_id'] ?? json['reserva']),
      reserva: json['reserva'] is Map<String, dynamic> ? Reserva.fromJson(json['reserva']) : null,
      metodo: stringValue(json['metodo']),
      monto: doubleValue(json['monto']),
      estado: stringValue(json['estado']),
      codigoOperacion: stringValue(json['codigo_operacion']),
      creadoEn: stringValue(json['creado_en']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'reserva': reservaId,
      'metodo': metodo,
      'monto': monto,
      'estado': estado,
      'codigo_operacion': codigoOperacion,
    };
  }
}

class PagoRequest {
  final int reservaId;
  final String metodo;
  final double monto;
  final String nombre;
  final String dni;
  final String email;
  final String telefono;

  PagoRequest({
    required this.reservaId,
    required this.metodo,
    required this.monto,
    required this.nombre,
    required this.dni,
    required this.email,
    required this.telefono,
  });

  Map<String, dynamic> toJson() {
    return {
      'reserva_id': reservaId,
      'metodo': metodo,
      'monto': monto,
      'datos_pasajero': {
        'nombre': nombre,
        'dni': dni,
        'email': email,
        'telefono': telefono,
      },
    };
  }
}
