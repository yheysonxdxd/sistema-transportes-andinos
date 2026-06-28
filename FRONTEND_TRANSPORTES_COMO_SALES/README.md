# Frontend Transportes - estilo sales_movil

Proyecto Flutter organizado igual que el ejemplo `sales_movil-develop`, pero adaptado para Transportes.

## Carpetas principales

```text
lib/
├── config/       # Configuración de API
├── database/     # SQLite local para historial
├── models/       # Modelos: Ruta, Bus, Viaje, Asiento, Reserva, Pago, Usuario
├── providers/    # Provider / ChangeNotifier
├── services/     # Consumo de API Django REST
└── screens/      # Pantallas por módulo
```

## Abrir en Android Studio

Abre esta carpeta completa:

```text
FRONTEND_TRANSPORTES_COMO_SALES
```

No abras solamente la carpeta `android`.

## Ejecutar

```bash
flutter pub get
flutter run
```

## Backend requerido

Debe estar prendido el backend Django de transportes en:

```text
http://localhost:3001
```

Desde el emulador Android se usa:

```text
http://10.0.2.2:3001
```

Eso está configurado en:

```text
lib/config/app_config.dart
```

## Usuario de prueba

```text
Correo: admin@transportes.com
Contraseña: 123456
```
