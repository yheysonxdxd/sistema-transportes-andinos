import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:transportes/providers/auth_provider.dart';
import 'package:transportes/screens/auth/login_screen.dart';
import 'package:transportes/screens/bus/list.dart';
import 'package:transportes/screens/pago/list.dart';
import 'package:transportes/screens/reserva/list.dart';
import 'package:transportes/screens/ruta/list.dart';
import 'package:transportes/screens/viaje/buscar.dart';
import 'package:transportes/screens/viaje/list.dart';

class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final usuario = context.watch<AuthProvider>().usuario;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E2A8A),
        elevation: 0,
        title: const Row(
          children: [
            Text('🚌', style: TextStyle(fontSize: 24)),
            SizedBox(width: 8),
            Text(
              'Transportes Andinos',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
      drawer: _drawer(context, usuario?.email ?? 'Modo demostración'),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _hero(context),
            _searchCard(context),
            _destinos(context),
            _modulos(context),
          ],
        ),
      ),
    );
  }

  Widget _hero(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 25, 20, 35),
      decoration: const BoxDecoration(
        color: Color(0xFF1E2A8A),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Text(
            'Viaja por el Perú',
            style: TextStyle(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.w900,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Encuentra viajes seguros, cómodos y rápidos.',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }

  Widget _searchCard(BuildContext context) {
    return Transform.translate(
      offset: const Offset(0, -25),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 18),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.12),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          children: [
            const Row(
              children: [
                Icon(Icons.location_on, color: Colors.redAccent),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Busca tu próximo viaje',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF6B00),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.search, color: Colors.white),
                label: const Text(
                  'Buscar viajes',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const BuscarViajesScreen(),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _destinos(BuildContext context) {
    final destinos = [
      {'nombre': 'Cusco', 'emoji': '🏔️', 'ruta': 'Lima - Cusco'},
      {'nombre': 'Arequipa', 'emoji': '🌋', 'ruta': 'Lima - Arequipa'},
      {'nombre': 'Juliaca', 'emoji': '🚌', 'ruta': 'Arequipa - Juliaca'},
      {'nombre': 'Puno', 'emoji': '🌊', 'ruta': 'Cusco - Puno'},
      {'nombre': 'Lima', 'emoji': '🏙️', 'ruta': 'Juliaca - Lima'},
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Destinos más viajados',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 145,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: destinos.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final d = destinos[index];
                return InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const BuscarViajesScreen(),
                      ),
                    );
                  },
                  child: Container(
                    width: 145,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFF1E2A8A),
                          Color(0xFF3346C6),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 12,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          d['emoji']!,
                          style: const TextStyle(fontSize: 32),
                        ),
                        const Spacer(),
                        Text(
                          d['nombre']!,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          d['ruta']!,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _modulos(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Módulos principales',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.25,
            children: [
              _card(
                context,
                Icons.search,
                'Buscar viajes',
                const BuscarViajesScreen(),
                const Color(0xFFFF6B00),
              ),
              _card(
                context,
                Icons.route,
                'Rutas',
                const RutaListScreen(),
                Colors.blue,
              ),
              _card(
                context,
                Icons.directions_bus,
                'Buses',
                const BusListScreen(),
                Colors.green,
              ),
              _card(
                context,
                Icons.payments,
                'Pagos',
                const PagoListScreen(),
                Colors.purple,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _drawer(BuildContext context, String correo) {
    return Drawer(
      child: ListView(
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              color: Color(0xFF1E2A8A),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('🚌', style: TextStyle(fontSize: 42)),
                const SizedBox(height: 8),
                const Text(
                  'Transportes Andinos',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  correo,
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          _drawerItem(context, Icons.search, 'Buscar viajes', const BuscarViajesScreen()),
          _drawerItem(context, Icons.route, 'Rutas', const RutaListScreen()),
          _drawerItem(context, Icons.directions_bus_filled, 'Buses', const BusListScreen()),
          _drawerItem(context, Icons.event_seat, 'Viajes', const ViajeListScreen()),
          _drawerItem(context, Icons.receipt_long, 'Reservas', const ReservaListScreen()),
          _drawerItem(context, Icons.payments, 'Pagos / Historial', const PagoListScreen()),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Cerrar sesión'),
            onTap: () {
              context.read<AuthProvider>().logout();
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                    (route) => false,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _drawerItem(
      BuildContext context,
      IconData icon,
      String title,
      Widget screen,
      ) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFF1E2A8A)),
      title: Text(title),
      onTap: () {
        Navigator.pop(context);
        Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
      },
    );
  }

  Widget _card(
      BuildContext context,
      IconData icon,
      String title,
      Widget screen,
      Color color,
      ) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              backgroundColor: color.withOpacity(0.12),
              radius: 28,
              child: Icon(icon, color: color, size: 32),
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}