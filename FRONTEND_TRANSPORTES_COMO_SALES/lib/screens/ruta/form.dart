import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:transportes/models/ruta.dart';
import 'package:transportes/providers/ruta_provider.dart';

class RutaFormScreen extends StatefulWidget {
  final Ruta? ruta;
  const RutaFormScreen({super.key, this.ruta});

  @override
  State<RutaFormScreen> createState() => _RutaFormScreenState();
}

class _RutaFormScreenState extends State<RutaFormScreen> {
  final nombre = TextEditingController();
  final origen = TextEditingController();
  final destino = TextEditingController();
  final distancia = TextEditingController(text: '0');
  final duracion = TextEditingController(text: '0');
  bool activo = true;

  @override
  void initState() {
    super.initState();
    final r = widget.ruta;
    if (r != null) {
      nombre.text = r.nombre;
      origen.text = r.origen;
      destino.text = r.destino;
      distancia.text = r.distanciaKm.toString();
      duracion.text = r.duracionHoras.toString();
      activo = r.activo;
    }
  }

  @override
  Widget build(BuildContext context) {
    final editando = widget.ruta != null;
    return Scaffold(
      appBar: AppBar(title: Text(editando ? 'Editar Ruta' : 'Formulario Ruta'), backgroundColor: Colors.blue),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            _input(nombre, 'Nombre', Icons.route),
            _input(origen, 'Origen', Icons.location_on),
            _input(destino, 'Destino', Icons.flag),
            _input(distancia, 'Distancia km', Icons.straighten, number: true),
            _input(duracion, 'Duración horas', Icons.timer, number: true),
            SwitchListTile(
              value: activo,
              title: const Text('Ruta activa'),
              onChanged: (value) => setState(() => activo = value),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: Icon(editando ? Icons.edit : Icons.save),
                label: Text(editando ? 'Editar' : 'Crear'),
                onPressed: () async {
                  final ruta = Ruta(
                    id: widget.ruta?.id ?? 0,
                    nombre: nombre.text,
                    origen: origen.text,
                    destino: destino.text,
                    distanciaKm: double.tryParse(distancia.text) ?? 0,
                    duracionHoras: double.tryParse(duracion.text) ?? 0,
                    activo: activo,
                  );
                  if (editando) {
                    await context.read<RutaProvider>().edit(widget.ruta!.id, ruta);
                  } else {
                    await context.read<RutaProvider>().save(ruta);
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
