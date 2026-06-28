import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:transportes/providers/viaje_provider.dart';
import 'package:transportes/screens/viaje/form.dart';

class ViajeListScreen extends StatefulWidget {
  const ViajeListScreen({super.key});

  @override
  State<ViajeListScreen> createState() => _ViajeListScreenState();
}

class _ViajeListScreenState extends State<ViajeListScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<ViajeProvider>().loadAll());
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ViajeProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Lista de Viajes'), backgroundColor: Colors.blue),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(context, MaterialPageRoute(builder: (_) => const ViajeFormScreen()));
          if (!mounted) return;
          context.read<ViajeProvider>().loadAll();
        },
        child: const Icon(Icons.add),
      ),
      body: _body(provider),
    );
  }

  Widget _body(ViajeProvider provider) {
    if (provider.loading) return const Center(child: CircularProgressIndicator());
    if (provider.error.isNotEmpty) return Center(child: Text(provider.error));
    if (provider.viajes.isEmpty) return const Center(child: Text('No hay viajes registrados'));
    return ListView.builder(
      itemCount: provider.viajes.length,
      itemBuilder: (context, index) {
        final viaje = provider.viajes[index];
        return Card(
          child: ListTile(
            leading: const Icon(Icons.event_seat, color: Colors.blue),
            title: Text(viaje.tituloRuta),
            subtitle: Text('Salida: ${viaje.fechaSalida}\nBus: ${viaje.bus?.placa ?? viaje.busId} - ${viaje.estado}'),
            isThreeLine: true,
            onTap: () async {
              await Navigator.push(context, MaterialPageRoute(builder: (_) => ViajeFormScreen(viaje: viaje)));
              if (!mounted) return;
              context.read<ViajeProvider>().loadAll();
            },
          ),
        );
      },
    );
  }
}
