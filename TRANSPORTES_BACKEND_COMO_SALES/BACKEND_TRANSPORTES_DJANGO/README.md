# Backend Transportes Andinos - Django REST Framework

Este backend está armado con una estructura parecida a `sales_api-main`:

```text
BACKEND_TRANSPORTES_DJANGO/
├── apps/
│   ├── usuario/
│   ├── ruta/
│   ├── bus/
│   ├── viaje/
│   ├── reserva/
│   └── pago/
├── config/
├── manage.py
├── requirements.txt
└── docker-compose.yml
```

## 1. Instalar

En Visual Studio Code abre esta carpeta y ejecuta:

```bash
python -m venv venv
venv\Scripts\activate
pip install -r requirements.txt
python manage.py makemigrations usuario ruta bus viaje reserva pago
python manage.py migrate
python manage.py seed_transportes
```

## 2. Arrancar backend

Para que funcione con el frontend Flutter que usa `10.0.2.2:3001`, arranca en el puerto 3001:

```bash
python manage.py runserver 0.0.0.0:3001
```

## 3. Usuario de prueba

```text
Correo: admin@transportes.com
Contraseña: 123456
```

## 4. Endpoints principales para la app móvil

```text
POST   /api/auth/login
GET    /api/viajes?origen=Arequipa&destino=Juliaca&fecha=2026-06-25
GET    /api/asientos/1
POST   /api/asientos/seleccionar
POST   /api/pagos
```

## 5. CRUD administrativo

```text
/api/usuarios/usuarios/
/api/rutas/rutas/
/api/rutas/tarifas/
/api/buses/buses/
/api/viajes-admin/viajes/
/api/viajes-admin/asientos/
/api/reservas/reservas/
/api/pagos-admin/pagos/
```

## 6. Base de datos

Por defecto está en SQLite para que puedas probar rápido.

Para usar PostgreSQL, edita `.env`:

```env
DB_ENGINE=postgres
POSTGRES_DB=transportes_db
POSTGRES_USER=postgres
POSTGRES_PASSWORD=tu_password
POSTGRES_HOST=localhost
POSTGRES_PORT=5432
```

Luego vuelve a ejecutar migraciones.
