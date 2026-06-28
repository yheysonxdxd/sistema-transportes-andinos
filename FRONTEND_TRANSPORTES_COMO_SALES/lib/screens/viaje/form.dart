import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:transportes/models/viaje.dart';
import 'package:transportes/providers/bus_provider.dart';
import 'package:transportes/providers/ruta_provider.dart';
import 'package:transportes/providers/viaje_provider.dart';

class ViajeFormScreen extends StatefulWidget {
  final Viaje? viaje;
  const ViajeFormScreen({super.key, this.viaje});

  @override
  State<ViajeFormScreen> createState() => _ViajeFormScreenState();
}

class _ViajeFormScreenState extends State<ViajeFormScreen> {
  int? rutaId;
  int? busId;
  final salida = TextEditingController();
  final llegada = TextEditingController();
  String estado = 'programado';

  @override
  void initState() {
    super.initState();
    final ahora = DateTime.now().add(const Duration(days: 1));
    salida.text = ahora.toIso8601String().substring(0, 16);
    llegada.text = ahora.add(const Duration(hours: 6)).toIso8601String().substring(0, 16);

    final v = widget.viaje;
    if (v != null) {
      rutaId = v.rutaId;
      busId = v.busId;
      salida.text = v.fechaSalida.length >= 16 ? v.fechaSalida.substring(0, 16) : v.fechaSalida;
      llegada.text = v.fechaLlegada.length >= 16 ? v.fechaLlegada.substring(0, 16) : v.fechaLlegada;
      estado = v.estado.isEmpty ? 'programado' : v.estado;
    }

    Future.microtask(() {
      context.read<RutaProvider>().loadAll();
      context.read<BusProvider>().loadAll();
    });
  }

  @override
  Widget build(BuildContext context) {
    final rutas = context.watch<RutaProvider>().rutas;
    final buses = context.watch<BusProvider>().buses;
    final editando = widget.viaje != null;

    return Scaffold(
      appBar: AppBar(title: Text(editando ? 'Editar Viaje' : 'Formulario Viaje'), backgroundColor: Colors.blue),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            DropdownButtonFormField<int>(
              value: rutaId,
              decoration: const InputDecoration(labelText: 'Ruta', border: OutlineInputBorder()),
              items: rutas.map((r) => DropdownMenuItem(value: r.id, child: Text(r.nombreCompleto))).toList(),
              onChanged: (value) => setState(() => rutaId = value),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<int>(
              value: busId,
              decoration: const InputDecoration(labelText: 'Bus', border: OutlineInputBorder()),
              items: buses.map((b) => DropdownMenuItem(value: b.id, child: Text('${b.placa} - ${b.modelo}'))).toList(),
              onChanged: (value) => setState(() => busId = value),
            ),
            const SizedBox(height: 10),
            _input(salida, 'Fecha salida: 2026-06-26T08:00', Icons.calendar_month),
            _input(llegada, 'Fecha llegada: 2026-06-26T14:00', Icons.calendar_today),
            DropdownButtonFormField<String>(
              value: estado,
              decoration: const InputDecoration(labelText: 'Estado', border: OutlineInputBorder()),
              items: const [
                DropdownMenuItem(value: 'programado', child: Text('Programado')),
                DropdownMenuItem(value: 'en_ruta', child: Text('En ruta')),
                DropdownMenuItem(value: 'finalizado', child: Text('Finalizado')),
                DropdownMenuItem(value: 'cancelado', child: Text('Cancelado')),
              ],
              onChanged: (value) => setState(() => estado = value ?? 'programado'),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: Icon(editando ? Icons.edit : Icons.save),
                label: Text(editando ? 'Editar' : 'Crear'),
                onPressed: () async {
                  if (rutaId == null || busId == null) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Seleccione ruta y bus')));
                    return;
                  }
                  final viaje = Viaje(
                    id: widget.viaje?.id ?? 0,
                    rutaId: rutaId!,
                    busId: busId!,
                    ruta: null,
                    bus: null,
                    fechaSalida: salida.text,
                    fechaLlegada: llegada.text,
                    estado: estado,
                    asientosDisponibles: 0,
                  );
                  if (editando) {
                    await context.read<ViajeProvider>().edit(widget.viaje!.id, viaje);
                  } else {
                    await context.read<ViajeProvider>().save(viaje);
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

  Widget _input(TextEditingController controller, String label, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(labelText: label, border: const OutlineInputBorder(), prefixIcon: Icon(icon)),
      ),
    );
  }
}
