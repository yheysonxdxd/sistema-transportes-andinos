import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:transportes/providers/bus_provider.dart';
import 'package:transportes/screens/bus/form.dart';

class BusListScreen extends StatefulWidget {
  const BusListScreen({super.key});

  @override
  State<BusListScreen> createState() => _BusListScreenState();
}

class _BusListScreenState extends State<BusListScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<BusProvider>().loadAll());
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BusProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Lista de Buses'), backgroundColor: Colors.blue),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(context, MaterialPageRoute(builder: (_) => const BusFormScreen()));
          if (!mounted) return;
          context.read<BusProvider>().loadAll();
        },
        child: const Icon(Icons.add),
      ),
      body: _body(provider),
    );
  }

  Widget _body(BusProvider provider) {
    if (provider.loading) return const Center(child: CircularProgressIndicator());
    if (provider.error.isNotEmpty) return Center(child: Text(provider.error));
    if (provider.buses.isEmpty) return const Center(child: Text('No hay buses registrados'));
    return ListView.builder(
      itemCount: provider.buses.length,
      itemBuilder: (context, index) {
        final bus = provider.buses[index];
        return Card(
          child: ListTile(
            leading: const Icon(Icons.directions_bus_filled, color: Colors.blue),
            title: Text('${bus.placa} - ${bus.modelo}'),
            subtitle: Text('${bus.capacidadTotal} asientos - ${bus.tipoAsiento} - ${bus.estado}'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              await Navigator.push(context, MaterialPageRoute(builder: (_) => BusFormScreen(bus: bus)));
              if (!mounted) return;
              context.read<BusProvider>().loadAll();
            },
          ),
        );
      },
    );
  }
}
