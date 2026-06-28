import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:transportes/providers/reserva_provider.dart';

class ReservaListScreen extends StatefulWidget {
  const ReservaListScreen({super.key});

  @override
  State<ReservaListScreen> createState() => _ReservaListScreenState();
}

class _ReservaListScreenState extends State<ReservaListScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<ReservaProvider>().loadAll());
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ReservaProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Reservas'), backgroundColor: Colors.blue),
      body: _body(provider),
    );
  }

  Widget _body(ReservaProvider provider) {
    if (provider.loading) return const Center(child: CircularProgressIndicator());
    if (provider.error.isNotEmpty) return Center(child: Text(provider.error));
    if (provider.reservas.isEmpty) return const Center(child: Text('No hay reservas'));
    return ListView.builder(
      itemCount: provider.reservas.length,
      itemBuilder: (context, index) {
        final reserva = provider.reservas[index];
        final ruta = reserva.viaje?.tituloRuta ?? 'Viaje #${reserva.viajeId}';
        final asiento = reserva.asiento?.codigo ?? 'Asiento #${reserva.asientoId}';
        return Card(
          child: ListTile(
            leading: const Icon(Icons.receipt_long, color: Colors.blue),
            title: Text('$ruta - $asiento'),
            subtitle: Text('Pasajero: ${reserva.pasajeroNombre}\nEstado: ${reserva.estado}'),
            isThreeLine: true,
          ),
        );
      },
    );
  }
}
