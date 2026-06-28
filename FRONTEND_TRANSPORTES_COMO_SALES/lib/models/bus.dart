import 'parsers.dart';

class Bus {
  final int id;
  final String placa;
  final String modelo;
  final int anio;
  final int numPisos;
  final int capacidadTotal;
  final bool tieneWifi;
  final bool tieneTv;
  final bool tieneUsb;
  final bool tieneBano;
  final bool tieneAire;
  final String tipoAsiento;
  final String nivelServicio;
  final String estado;

  Bus({
    required this.id,
    required this.placa,
    required this.modelo,
    required this.anio,
    required this.numPisos,
    required this.capacidadTotal,
    required this.tieneWifi,
    required this.tieneTv,
    required this.tieneUsb,
    required this.tieneBano,
    required this.tieneAire,
    required this.tipoAsiento,
    required this.nivelServicio,
    required this.estado,
  });

  factory Bus.fromJson(Map<String, dynamic> json) {
    return Bus(
      id: intValue(json['id']),
      placa: stringValue(json['placa']),
      modelo: stringValue(json['modelo']),
      anio: intValue(json['anio']),
      numPisos: intValue(json['num_pisos']),
      capacidadTotal: intValue(json['capacidad_total']),
      tieneWifi: boolValue(json['tiene_wifi']),
      tieneTv: boolValue(json['tiene_tv']),
      tieneUsb: boolValue(json['tiene_usb']),
      tieneBano: boolValue(json['tiene_bano']),
      tieneAire: boolValue(json['tiene_aire']),
      tipoAsiento: stringValue(json['tipo_asiento']),
      nivelServicio: stringValue(json['nivel_servicio']),
      estado: stringValue(json['estado']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'placa': placa,
      'modelo': modelo,
      'anio': anio,
      'num_pisos': numPisos,
      'capacidad_total': capacidadTotal,
      'tiene_wifi': tieneWifi,
      'tiene_tv': tieneTv,
      'tiene_usb': tieneUsb,
      'tiene_bano': tieneBano,
      'tiene_aire': tieneAire,
      'tipo_asiento': tipoAsiento,
      'nivel_servicio': nivelServicio,
      'estado': estado,
    };
  }
}
