import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:transportes/providers/ruta_provider.dart';
import 'package:transportes/screens/ruta/form.dart';

class RutaListScreen extends StatefulWidget {
  const RutaListScreen({super.key});

  @override
  State<RutaListScreen> createState() => _RutaListScreenState();
}

class _RutaListScreenState extends State<RutaListScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<RutaProvider>().loadAll());
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RutaProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Lista de Rutas'), backgroundColor: Colors.blue),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(context, MaterialPageRoute(builder: (_) => const RutaFormScreen()));
          if (!mounted) return;
          context.read<RutaProvider>().loadAll();
        },
        child: const Icon(Icons.add),
      ),
      body: _body(provider),
    );
  }

  Widget _body(RutaProvider provider) {
    if (provider.loading) return const Center(child: CircularProgressIndicator());
    if (provider.error.isNotEmpty) return Center(child: Text(provider.error));
    if (provider.rutas.isEmpty) return const Center(child: Text('No hay rutas registradas'));

    return ListView.builder(
      itemCount: provider.rutas.length,
      itemBuilder: (context, index) {
        final ruta = provider.rutas[index];
        return Card(
          child: ListTile(
            leading: const Icon(Icons.route, color: Colors.blue),
            title: Text(ruta.nombreCompleto),
            subtitle: Text('${ruta.distanciaKm} km - ${ruta.duracionHoras} horas - S/ ${ruta.precioBase().toStringAsFixed(2)}'),
            trailing: Icon(ruta.activo ? Icons.check_circle : Icons.cancel, color: ruta.activo ? Colors.green : Colors.red),
            onTap: () async {
              await Navigator.push(context, MaterialPageRoute(builder: (_) => RutaFormScreen(ruta: ruta)));
              if (!mounted) return;
              context.read<RutaProvider>().loadAll();
            },
          ),
        );
      },
    );
  }
}
