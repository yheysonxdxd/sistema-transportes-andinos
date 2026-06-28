import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:transportes/models/viaje.dart';
import 'package:transportes/providers/viaje_provider.dart';
import 'package:transportes/screens/viaje/asientos.dart';

class BuscarViajesScreen extends StatefulWidget {
  const BuscarViajesScreen({super.key});

  @override
  State<BuscarViajesScreen> createState() => _BuscarViajesScreenState();
}

class _BuscarViajesScreenState extends State<BuscarViajesScreen> {
  final origen = TextEditingController(text: 'Arequipa');
  final destino = TextEditingController(text: 'Juliaca');
  final fecha = TextEditingController(text: DateTime.now().add(const Duration(days: 1)).toString().substring(0, 10));

  final accesos = const [
    ['Arequipa', 'Juliaca'],
    ['Juliaca', 'Arequipa'],
    ['Puno', 'Juliaca'],
    ['Juliaca', 'Puno'],
    ['Cusco', 'Juliaca'],
    ['Juliaca', 'Cusco'],
    ['Arequipa', 'Puno'],
    ['Lima', 'Juliaca'],
  ];

  @override
  void initState() {
    super.initState();
    Future.microtask(_buscar);
  }

  Future<void> _buscar() async {
    await context.read<ViajeProvider>().buscar(origen.text, destino.text, fecha.text);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ViajeProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Buscar viajes'), backgroundColor: Colors.blue),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(child: _input(origen, 'Origen')),
                const SizedBox(width: 8),
                Expanded(child: _input(destino, 'Destino')),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: _input(fecha, 'Fecha yyyy-mm-dd')),
                const SizedBox(width: 8),
                ElevatedButton.icon(onPressed: _buscar, icon: const Icon(Icons.search), label: const Text('Buscar')),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 42,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: accesos.map((r) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ActionChip(
                      label: Text('${r[0]} → ${r[1]}'),
                      onPressed: () {
                        origen.text = r[0];
                        destino.text = r[1];
                        _buscar();
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
            const Divider(),
            Expanded(child: _resultados(provider)),
          ],
        ),
      ),
    );
  }

  Widget _input(TextEditingController controller, String label) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
    );
  }

  Widget _resultados(ViajeProvider provider) {
    if (provider.loading) return const Center(child: CircularProgressIndicator());
    if (provider.error.isNotEmpty) return Center(child: Text(provider.error));
    if (provider.resultados.isEmpty) return const Center(child: Text('No hay viajes para esa búsqueda'));
    return ListView.builder(
      itemCount: provider.resultados.length,
      itemBuilder: (context, index) => _viajeCard(context, provider.resultados[index]),
    );
  }

  Widget _viajeCard(BuildContext context, Viaje viaje) {
    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(viaje.tituloRuta, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text('Salida: ${viaje.fechaSalida}'),
            Text('Llegada: ${viaje.fechaLlegada}'),
            Text('Bus: ${viaje.bus?.placa ?? ''} - ${viaje.bus?.modelo ?? ''}'),
            Text('Asientos disponibles: ${viaje.asientosDisponibles}'),
            Text('Precio desde: S/ ${viaje.precioBase.toStringAsFixed(2)}'),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.event_seat),
                label: const Text('Seleccionar asiento'),
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => AsientosScreen(viaje: viaje)));
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
