import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:transportes/providers/auth_provider.dart';
import 'package:transportes/providers/bus_provider.dart';
import 'package:transportes/providers/pago_provider.dart';
import 'package:transportes/providers/reserva_provider.dart';
import 'package:transportes/providers/ruta_provider.dart';
import 'package:transportes/providers/viaje_provider.dart';
import 'package:transportes/screens/auth/login_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => RutaProvider()),
        ChangeNotifierProvider(create: (_) => BusProvider()),
        ChangeNotifierProvider(create: (_) => ViajeProvider()),
        ChangeNotifierProvider(create: (_) => ReservaProvider()),
        ChangeNotifierProvider(create: (_) => PagoProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Transportes Andinos',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          useMaterial3: false,
        ),
        home: const LoginScreen(),
      ),
    );
  }
}
