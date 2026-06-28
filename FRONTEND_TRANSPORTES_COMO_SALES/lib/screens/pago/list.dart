import 'dart:convert' as convert;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:transportes/database/database_helper.dart';
import 'package:transportes/providers/pago_provider.dart';
import 'package:transportes/services/pago_service.dart';

class PagoListScreen extends StatefulWidget {
  const PagoListScreen({super.key});

  @override
  State<PagoListScreen> createState() => _PagoListScreenState();
}

class _PagoListScreenState extends State<PagoListScreen> {
  bool sincronizando = false;
  List<Map<String, dynamic>> pendientes = [];

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      await context.read<PagoProvider>().loadAll();
      await _cargarPendientes();
    });
  }

  Future<void> _cargarPendientes() async {
    final data = await DatabaseHelper.instance.listarComprasPendientes();
    if (!mounted) return;
    setState(() => pendientes = data);
  }

  Future<void> _recargarTodo() async {
    await context.read<PagoProvider>().loadAll();
    await _cargarPendientes();
  }

  Future<void> _sincronizarPendientes() async {
    if (pendientes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No hay compras pendientes para sincronizar')),
      );
      return;
    }

    setState(() => sincronizando = true);

    int correctos = 0;
    int errores = 0;

    for (final item in pendientes) {
      try {
        final reservaIdsRaw = item['reserva_ids_json']?.toString() ?? '[]';
        final List<dynamic> reservaIdsJson = convert.jsonDecode(reservaIdsRaw);

        final reservaIds = reservaIdsJson
            .map((e) => int.tryParse(e.toString()))
            .whereType<int>()
            .toList();

        if (reservaIds.isEmpty) {
          throw Exception('La compra pendiente no tiene reservas');
        }

        final respuesta = await PagoService().procesarPagoMultiple(
          reservaIds: reservaIds,
          metodo: item['metodo']?.toString() ?? 'yape',
          datosPasajero: {
            'nombre': item['pasajero']?.toString() ?? '',
            'dni': item['dni']?.toString() ?? '',
            'email': item['email']?.toString() ?? '',
            'telefono': item['telefono']?.toString() ?? '',
          },
        );

        await DatabaseHelper.instance.marcarCompraSincronizada(
          id: item['id'],
          codigoOperacion: respuesta['codigo_operacion']?.toString(),
        );

        await _guardarHistorialSincronizado(item, respuesta);

        correctos++;
      } catch (e) {
        errores++;

        await DatabaseHelper.instance.marcarCompraConError(
          id: item['id'],
          error: e.toString(),
        );
      }
    }

    if (!mounted) return;

    await _recargarTodo();

    setState(() => sincronizando = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Sincronización terminada. Correctos: $correctos | Errores: $errores',
        ),
      ),
    );
  }

  Future<void> _guardarHistorialSincronizado(
      Map<String, dynamic> item,
      Map<String, dynamic> respuesta,
      ) async {
    final pagos = respuesta['pagos'];
    final codigoOperacion = respuesta['codigo_operacion']?.toString() ?? '';

    if (pagos is List && pagos.isNotEmpty) {
      for (final pago in pagos) {
        await DatabaseHelper.instance.insertarHistorial({
          'pago_id': pago['pago_id'],
          'reserva_id': pago['reserva_id'],
          'pasajero': item['pasajero'],
          'dni': item['dni'],
          'ruta': item['ruta'],
          'asiento': pago['asiento']?.toString() ?? item['asientos_texto'],
          'metodo': item['metodo'],
          'monto': pago['monto'] ?? item['monto'],
          'estado': 'sincronizado',
          'codigo_operacion': codigoOperacion,
          'sincronizado': 1,
          'creado_en': DateTime.now().toIso8601String(),
        });
      }
    } else {
      await DatabaseHelper.instance.insertarHistorial({
        'pago_id': null,
        'reserva_id': null,
        'pasajero': item['pasajero'],
        'dni': item['dni'],
        'ruta': item['ruta'],
        'asiento': item['asientos_texto'],
        'metodo': item['metodo'],
        'monto': item['monto'],
        'estado': 'sincronizado',
        'codigo_operacion': codigoOperacion,
        'sincronizado': 1,
        'creado_en': DateTime.now().toIso8601String(),
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PagoProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pagos / Historial'),
        backgroundColor: Colors.blue,
        actions: [
          IconButton(
            onPressed: sincronizando ? null : _recargarTodo,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: provider.loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
        padding: const EdgeInsets.all(12),
        children: [
          if (provider.error.isNotEmpty)
            Card(
              color: Colors.orange.shade50,
              child: const ListTile(
                leading: Icon(Icons.wifi_off, color: Colors.orange),
                title: Text('Modo offline'),
                subtitle: Text(
                  'No se pudo conectar al backend. Se muestra solo el historial local.',
                ),
              ),
            ),
          if (pendientes.isNotEmpty)
            Card(
              color: Colors.orange.shade50,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Compras pendientes de sincronización',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text('Pendientes: ${pendientes.length}'),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: sincronizando ? null : _sincronizarPendientes,
                        icon: sincronizando
                            ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                            : const Icon(Icons.sync),
                        label: Text(
                          sincronizando
                              ? 'Sincronizando...'
                              : 'Sincronizar pendientes',
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

          const Text(
            'Historial local SQLite',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),

          if (provider.historial.isEmpty)
            const Text('Aún no hay pagos guardados localmente'),

          ...provider.historial.map((h) {
            final sincronizado = h['sincronizado'] == 1;
            final estado = h['estado']?.toString() ?? '';

            return Card(
              child: ListTile(
                leading: Icon(
                  sincronizado ? Icons.payments : Icons.sync_problem,
                  color: sincronizado ? Colors.green : Colors.orange,
                ),
                title: Text('${h['ruta']} - Asiento ${h['asiento']}'),
                subtitle: Text(
                  'Pasajero: ${h['pasajero']}\n'
                      'Método: ${h['metodo']} | Monto: S/ ${h['monto']}\n'
                      'Estado: $estado | Sincronizado: ${sincronizado ? 'Sí' : 'No'}',
                ),
                isThreeLine: true,
              ),
            );
          }),

          const Divider(height: 30),

          const Text(
            'Pagos del backend',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),

          if (provider.pagos.isEmpty)
            const Text('No hay pagos en el backend'),

          ...provider.pagos.map((p) {
            return Card(
              child: ListTile(
                leading: const Icon(Icons.receipt, color: Colors.blue),
                title: Text('Pago #${p.id} - Reserva #${p.reservaId}'),
                subtitle: Text(
                  'Método: ${p.metodo}\n'
                      'Monto: S/ ${p.monto.toStringAsFixed(2)} | Estado: ${p.estado}',
                ),
                isThreeLine: true,
              ),
            );
          }),
        ],
      ),
    );
  }
}