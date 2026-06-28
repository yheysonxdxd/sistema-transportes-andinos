import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:transportes/models/bus.dart';
import 'package:transportes/providers/bus_provider.dart';

class BusFormScreen extends StatefulWidget {
  final Bus? bus;
  const BusFormScreen({super.key, this.bus});

  @override
  State<BusFormScreen> createState() => _BusFormScreenState();
}

class _BusFormScreenState extends State<BusFormScreen> {
  final placa = TextEditingController();
  final modelo = TextEditingController();
  final anio = TextEditingController(text: '2024');
  final pisos = TextEditingController(text: '1');
  final capacidad = TextEditingController(text: '40');
  final tipoAsiento = TextEditingController(text: 'semi-cama');
  final nivelServicio = TextEditingController(text: 'ejecutivo');
  String estado = 'activo';
  bool wifi = true;
  bool tv = true;
  bool usb = false;
  bool bano = true;
  bool aire = false;

  @override
  void initState() {
    super.initState();
    final b = widget.bus;
    if (b != null) {
      placa.text = b.placa;
      modelo.text = b.modelo;
      anio.text = b.anio.toString();
      pisos.text = b.numPisos.toString();
      capacidad.text = b.capacidadTotal.toString();
      tipoAsiento.text = b.tipoAsiento;
      nivelServicio.text = b.nivelServicio;
      estado = b.estado.isEmpty ? 'activo' : b.estado;
      wifi = b.tieneWifi;
      tv = b.tieneTv;
      usb = b.tieneUsb;
      bano = b.tieneBano;
      aire = b.tieneAire;
    }
  }

  @override
  Widget build(BuildContext context) {
    final editando = widget.bus != null;
    return Scaffold(
      appBar: AppBar(title: Text(editando ? 'Editar Bus' : 'Formulario Bus'), backgroundColor: Colors.blue),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            _input(placa, 'Placa', Icons.confirmation_number),
            _input(modelo, 'Modelo', Icons.directions_bus),
            _input(anio, 'Año', Icons.calendar_month, number: true),
            _input(pisos, 'Número de pisos', Icons.layers, number: true),
            _input(capacidad, 'Capacidad total', Icons.event_seat, number: true),
            _input(tipoAsiento, 'Tipo de asiento', Icons.airline_seat_recline_extra),
            _input(nivelServicio, 'Nivel de servicio', Icons.star),
            DropdownButtonFormField<String>(
              value: estado,
              decoration: const InputDecoration(labelText: 'Estado', border: OutlineInputBorder()),
              items: const [
                DropdownMenuItem(value: 'activo', child: Text('Activo')),
                DropdownMenuItem(value: 'mantenimiento', child: Text('Mantenimiento')),
                DropdownMenuItem(value: 'inactivo', child: Text('Inactivo')),
              ],
              onChanged: (value) => setState(() => estado = value ?? 'activo'),
            ),
            CheckboxListTile(value: wifi, title: const Text('WiFi'), onChanged: (v) => setState(() => wifi = v ?? false)),
            CheckboxListTile(value: tv, title: const Text('TV'), onChanged: (v) => setState(() => tv = v ?? false)),
            CheckboxListTile(value: usb, title: const Text('USB'), onChanged: (v) => setState(() => usb = v ?? false)),
            CheckboxListTile(value: bano, title: const Text('Baño'), onChanged: (v) => setState(() => bano = v ?? false)),
            CheckboxListTile(value: aire, title: const Text('Aire acondicionado'), onChanged: (v) => setState(() => aire = v ?? false)),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: Icon(editando ? Icons.edit : Icons.save),
                label: Text(editando ? 'Editar' : 'Crear'),
                onPressed: () async {
                  final bus = Bus(
                    id: widget.bus?.id ?? 0,
                    placa: placa.text,
                    modelo: modelo.text,
                    anio: int.tryParse(anio.text) ?? 2024,
                    numPisos: int.tryParse(pisos.text) ?? 1,
                    capacidadTotal: int.tryParse(capacidad.text) ?? 40,
                    tieneWifi: wifi,
                    tieneTv: tv,
                    tieneUsb: usb,
                    tieneBano: bano,
                    tieneAire: aire,
                    tipoAsiento: tipoAsiento.text,
                    nivelServicio: nivelServicio.text,
                    estado: estado,
                  );
                  if (editando) {
                    await context.read<BusProvider>().edit(widget.bus!.id, bus);
                  } else {
                    await context.read<BusProvider>().save(bus);
                  }
                  if (!mounted) return;
                  Navigator.pop(context);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _input(TextEditingController controller, String label, IconData icon, {bool number = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: controller,
        keyboardType: number ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(labelText: label, border: const OutlineInputBorder(), prefixIcon: Icon(icon)),
      ),
    );
  }
}
