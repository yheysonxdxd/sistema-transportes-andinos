import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:transportes/models/asiento.dart';
import 'package:transportes/models/viaje.dart';
import 'package:transportes/providers/viaje_provider.dart';
import 'package:transportes/screens/pago/form.dart';

class AsientosScreen extends StatefulWidget {
  final Viaje viaje;

  const AsientosScreen({
    super.key,
    required this.viaje,
  });

  @override
  State<AsientosScreen> createState() => _AsientosScreenState();
}

class _AsientosScreenState extends State<AsientosScreen> {
  final List<Asiento> asientosSeleccionados = [];
  bool reservando = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(
          () => context.read<ViajeProvider>().loadAsientos(widget.viaje.id),
    );
  }

  bool _estaSeleccionado(Asiento asiento) {
    return asientosSeleccionados.any((a) => a.id == asiento.id);
  }

  void _marcarAsiento(Asiento asiento) {
    setState(() {
      if (_estaSeleccionado(asiento)) {
        asientosSeleccionados.removeWhere((a) => a.id == asiento.id);
      } else {
        asientosSeleccionados.add(asiento);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ViajeProvider>();
    final viaje = provider.viajeSeleccionado ?? widget.viaje;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Seleccionar asientos'),
        backgroundColor: Colors.blue,
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: ListTile(
                leading: const Icon(Icons.directions_bus, color: Colors.blue),
                title: Text(viaje.tituloRuta),
                subtitle: Text(
                  'Salida: ${viaje.fechaSalida}\n'
                      'Precio unitario: S/ ${viaje.precioBase.toStringAsFixed(2)}',
                ),
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Leyenda: azul disponible, verde seleccionado, gris ocupado',
            ),

            const SizedBox(height: 8),

            Expanded(
              child: _grid(provider, viaje),
            ),

            const SizedBox(height: 8),

            if (asientosSeleccionados.isNotEmpty)
              Card(
                color: Colors.blue.shade50,
                child: ListTile(
                  leading: const Icon(Icons.event_seat, color: Colors.blue),
                  title: Text(
                    'Asientos seleccionados: ${asientosSeleccionados.map((a) => a.codigo).join(', ')}',
                  ),
                  subtitle: Text(
                    'Cantidad: ${asientosSeleccionados.length}',
                  ),
                ),
              ),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: reservando
                    ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
                    : const Icon(Icons.payment),
                label: Text(
                  asientosSeleccionados.isEmpty
                      ? 'Seleccione uno o varios asientos'
                      : 'Continuar con ${asientosSeleccionados.length} asiento(s)',
                ),
                onPressed: asientosSeleccionados.isEmpty || reservando
                    ? null
                    : () => _continuarPago(viaje),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _grid(ViajeProvider provider, Viaje viaje) {
    if (provider.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.error.isNotEmpty) {
      return Center(child: Text(provider.error));
    }

    if (provider.asientos.isEmpty) {
      return const Center(
        child: Text('No hay asientos para este viaje'),
      );
    }

    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
      ),
      itemCount: provider.asientos.length,
      itemBuilder: (context, index) {
        final asiento = provider.asientos[index];
        return _asientoButton(asiento);
      },
    );
  }

  Widget _asientoButton(Asiento asiento) {
    final seleccionado = _estaSeleccionado(asiento);

    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: !asiento.disponible
            ? Colors.grey
            : seleccionado
            ? Colors.green
            : Colors.blue,
      ),
      onPressed: !asiento.disponible ? null : () => _marcarAsiento(asiento),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.event_seat),
          Text(asiento.codigo),
        ],
      ),
    );
  }

  Future<void> _continuarPago(Viaje viaje) async {
    setState(() => reservando = true);

    try {
      final List<int> reservaIds = [];

      for (final asiento in asientosSeleccionados) {
        final seleccion = await context
            .read<ViajeProvider>()
            .seleccionarAsiento(viaje.id, asiento.id);

        reservaIds.add(seleccion.reservaId);
      }

      if (!mounted) return;

      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PagoFormScreen(
            viaje: viaje,
            asientos: List<Asiento>.from(asientosSeleccionados),
            reservaIds: reservaIds,
          ),
        ),
      );

      if (!mounted) return;

      setState(() {
        asientosSeleccionados.clear();
      });

      await context.read<ViajeProvider>().loadAsientos(viaje.id);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }

    if (mounted) {
      setState(() => reservando = false);
    }
  }
}