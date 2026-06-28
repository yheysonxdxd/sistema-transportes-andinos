class AppConfig {
  // Backend para emulador Android
  static const String baseUrl = 'http://10.0.2.2:3001';

  // API principal
  static const String apiUrl = '$baseUrl/api';

  // Auth
  static const String login = '$apiUrl/auth/login/';

  // App móvil
  static const String viajesDisponibles = '$apiUrl/viajes/';
  static const String asientos = '$apiUrl/asientos/';
  static const String seleccionarAsiento = '$apiUrl/asientos/seleccionar/';

  // Pagos normales para la app
  static const String pagos = '$apiUrl/pagos/';
  static const String pagosMultiple = '$apiUrl/pagos/multiple/';

  // CRUD administrativo
  static const String usuariosAdmin = '$apiUrl/usuarios/usuarios/';
  static const String rutasAdmin = '$apiUrl/rutas/rutas/';
  static const String busesAdmin = '$apiUrl/buses/buses/';
  static const String viajesAdmin = '$apiUrl/viajes-admin/viajes/';
  static const String reservasAdmin = '$apiUrl/reservas/reservas/';
  static const String pagosAdmin = '$apiUrl/pagos-admin/pagos/';
}