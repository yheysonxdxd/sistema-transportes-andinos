import 'package:flutter/material.dart';
import 'package:transportes/database/database_helper.dart';
import 'package:transportes/models/asiento.dart';
import 'package:transportes/models/viaje.dart';
import 'package:transportes/services/pago_service.dart';

class PagoFormScreen extends StatefulWidget {
  final Viaje viaje;

  // Para compra normal de 1 asiento
  final Asiento? asiento;
  final int? reservaId;

  // Para compra multiple de varios asientos
  final List<Asiento>? asientos;
  final List<int>? reservaIds;

  const PagoFormScreen({
    super.key,
    required this.viaje,
    this.asiento,
    this.reservaId,
    this.asientos,
    this.reservaIds,
  });

  @override
  State<PagoFormScreen> createState() => _PagoFormScreenState();
}

class _PagoFormScreenState extends State<PagoFormScreen> {
  final nombre = TextEditingController();
  final dni = TextEditingController();
  final email = TextEditingController();
  final telefono = TextEditingController();
  late TextEditingController monto;

  String metodo = 'yape';
  bool loading = false;

  List<Asiento> get listaAsientos {
    if (widget.asientos != null && widget.asientos!.isNotEmpty) {
      return widget.asientos!;
    }
    if (widget.asiento != null) {
      return [widget.asiento!];
    }
    return [];
  }

  List<int> get listaReservaIds {
    if (widget.reservaIds != null && widget.reservaIds!.isNotEmpty) {
      return widget.reservaIds!;
    }
    if (widget.reservaId != null) {
      return [widget.reservaId!];
    }
    return [];
  }

  bool get esCompraMultiple => listaReservaIds.length > 1;

  @override
  void initState() {
    super.initState();

    final precioUnitario =
    widget.viaje.precioBase == 0 ? 45.0 : widget.viaje.precioBase;

    final total = precioUnitario * listaReservaIds.length;

    monto = TextEditingController(text: total.toStringAsFixed(2));
  }

  @override
  void dispose() {
    nombre.dispose();
    dni.dispose();
    email.dispose();
    telefono.dispose();
    monto.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final codigosAsientos = listaAsientos.map((a) => a.codigo).join(', ');
    final reservasTexto = listaReservaIds.join(', ');

    return Scaffold(
      appBar: AppBar(
        title: Text(
          esCompraMultiple ? 'Pago de varios pasajes' : 'Pago de pasaje',
        ),
        backgroundColor: Colors.blue,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Card(
              child: ListTile(
                leading: const Icon(Icons.receipt_long, color: Colors.blue),
                title: Text(widget.viaje.tituloRuta),
                subtitle: Text(
                  esCompraMultiple
                      ? 'Asientos: $codigosAsientos\nReservas: $reservasTexto'
                      : 'Asiento: $codigosAsientos | Reserva: $reservasTexto',
                ),
              ),
            ),

            if (esCompraMultiple)
              Card(
                color: Colors.blue.shade50,
                child: ListTile(
                  leading: const Icon(Icons.info, color: Colors.blue),
                  title: const Text('Compra múltiple'),
                  subtitle: Text(
                    'Una sola persona comprará ${listaReservaIds.length} pasajes.',
                  ),
                ),
              ),

            _input(nombre, 'Nombre del comprador', Icons.person),
            _input(dni, 'DNI del comprador', Icons.badge, number: true),
            _input(email, 'Correo', Icons.email),
            _input(telefono, 'Teléfono', Icons.phone, number: true),

            DropdownButtonFormField<String>(
              value: metodo,
              decoration: const InputDecoration(
                labelText: 'Método de pago',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'yape', child: Text('Yape')),
                DropdownMenuItem(value: 'plin', child: Text('Plin')),
                DropdownMenuItem(value: 'culqi', child: Text('Tarjeta / Culqi')),
                DropdownMenuItem(value: 'efectivo', child: Text('Efectivo')),
              ],
              onChanged: (value) => setState(() => metodo = value ?? 'yape'),
            ),

            const SizedBox(height: 10),

            _input(monto, 'Monto total', Icons.payments, number: true),

            const SizedBox(height: 10),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: loading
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
                  esCompraMultiple
                      ? 'Confirmar compra de ${listaReservaIds.length} pasajes'
                      : 'Confirmar pago',
                ),
                onPressed: loading ? null : _procesarPago,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _input(
      TextEditingController controller,
      String label,
      IconData icon, {
        bool number = false,
      }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: controller,
        keyboardType: number ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          prefixIcon: Icon(icon),
        ),
      ),
    );
  }

  Future<void> _procesarPago() async {
    if (nombre.text.trim().isEmpty || dni.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ingrese nombre y DNI')),
      );
      return;
    }

    if (listaReservaIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No hay reservas para pagar')),
      );
      return;
    }

    setState(() => loading = true);

    try {
      final respuesta = await PagoService().procesarPagoMultiple(
        reservaIds: listaReservaIds,
        metodo: metodo,
        datosPasajero: {
          'nombre': nombre.text.trim(),
          'dni': dni.text.trim(),
          'email': email.text.trim(),
          'telefono': telefono.text.trim(),
        },
      );

      await _guardarHistorialConfirmado(respuesta);

      if (!mounted) return;

      final codigoOperacion = respuesta['codigo_operacion'] ?? 'Sin código';
      final total = respuesta['total'] ?? monto.text;
      final cantidad = respuesta['cantidad_asientos'] ?? listaReservaIds.length;
      final codigosAsientos = listaAsientos.map((a) => a.codigo).join(', ');

      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Compra confirmada'),
          content: Text(
            'Código: $codigoOperacion\n'
                'Comprador: ${nombre.text}\n'
                'DNI: ${dni.text}\n'
                'Cantidad de pasajes: $cantidad\n'
                'Asientos: $codigosAsientos\n'
                'Total: S/ $total\n'
                'Método: $metodo\n'
                'Estado: sincronizado con backend',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);

                int count = 0;
                Navigator.popUntil(context, (route) {
                  return count++ >= 3 || route.isFirst;
                });
              },
              child: const Text('Aceptar'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;

      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('No se pudo realizar la compra'),
          content: const Text(
            'No hay conexión con el backend o ocurrió un error.\n\n'
                'Por seguridad, la compra NO se guardó, NO se pagó y NO se confirmó.\n\n'
                'Vuelve a intentarlo cuando tengas conexión.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Aceptar'),
            ),
          ],
        ),
      );
    }

    if (mounted) setState(() => loading = false);
  }

  Future<void> _guardarHistorialConfirmado(
      Map<String, dynamic> respuesta,
      ) async {
    final db = DatabaseHelper.instance;
    final pagos = respuesta['pagos'];

    final codigoOperacion = respuesta['codigo_operacion']?.toString() ?? '';
    final precioUnitario =
    widget.viaje.precioBase == 0 ? 45.0 : widget.viaje.precioBase;

    if (pagos is List && pagos.isNotEmpty) {
      for (int i = 0; i < pagos.length; i++) {
        final pago = pagos[i];
        final asientoTexto = i < listaAsientos.length
            ? listaAsientos[i].codigo
            : pago['asiento']?.toString() ?? '';

        await db.insertarHistorial({
          'pago_id': pago['pago_id'],
          'reserva_id': pago['reserva_id'],
          'pasajero': nombre.text.trim(),
          'dni': dni.text.trim(),
          'ruta': widget.viaje.tituloRuta,
          'asiento': asientoTexto,
          'metodo': metodo,
          'monto': pago['monto'] ?? precioUnitario,
          'estado': 'confirmado',
          'codigo_operacion': codigoOperacion,
          'sincronizado': 1,
          'creado_en': DateTime.now().toIso8601String(),
        });
      }
    } else {
      for (int i = 0; i < listaReservaIds.length; i++) {
        final asientoTexto =
        i < listaAsientos.length ? listaAsientos[i].codigo : '';

        await db.insertarHistorial({
          'pago_id': null,
          'reserva_id': listaReservaIds[i],
          'pasajero': nombre.text.trim(),
          'dni': dni.text.trim(),
          'ruta': widget.viaje.tituloRuta,
          'asiento': asientoTexto,
          'metodo': metodo,
          'monto': precioUnitario,
          'estado': 'confirmado',
          'codigo_operacion': codigoOperacion,
          'sincronizado': 1,
          'creado_en': DateTime.now().toIso8601String(),
        });
      }
    }
  }
}