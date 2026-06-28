from datetime import timedelta
from decimal import Decimal
from django.core.management.base import BaseCommand
from django.utils import timezone

from apps.usuario.models import Usuario
from apps.ruta.models import Ruta, Tarifa
from apps.bus.models import Bus
from apps.viaje.models import Viaje, Asiento


class Command(BaseCommand):
    help = 'Carga datos iniciales de Transportes Andinos: usuarios, rutas, buses, viajes y asientos.'

    def handle(self, *args, **options):
        admin, created = Usuario.objects.get_or_create(
            email='admin@transportes.com',
            defaults={
                'nombre': 'Administrador Transportes',
                'password': '123456',
                'rol': 'admin',
                'es_principal': True,
                'activo': True,
            }
        )
        if created:
            self.stdout.write(self.style.SUCCESS('Usuario admin creado: admin@transportes.com / 123456'))
        else:
            self.stdout.write('Usuario admin ya existe: admin@transportes.com')

        buses_data = [
            {'placa': 'V7A-901', 'modelo': 'Mercedes Benz Marcopolo', 'anio': 2023, 'num_pisos': 2, 'capacidad_total': 40, 'nivel_servicio': 'ejecutivo', 'tipo_asiento': 'semi-cama'},
            {'placa': 'B8K-202', 'modelo': 'Volvo 9800 DD', 'anio': 2024, 'num_pisos': 2, 'capacidad_total': 40, 'nivel_servicio': 'premium', 'tipo_asiento': 'cama'},
            {'placa': 'C5P-720', 'modelo': 'Scania Touring', 'anio': 2022, 'num_pisos': 1, 'capacidad_total': 36, 'nivel_servicio': 'economico', 'tipo_asiento': 'normal'},
        ]
        buses = []
        for data in buses_data:
            placa = data.pop('placa')
            bus, _ = Bus.objects.get_or_create(placa=placa, defaults=data)
            data['placa'] = placa
            buses.append(bus)

        rutas_data = [
            ('Arequipa - Juliaca', 'Arequipa', 'Juliaca', Decimal('280.00'), Decimal('5.50'), Decimal('45.00'), Decimal('65.00')),
            ('Juliaca - Arequipa', 'Juliaca', 'Arequipa', Decimal('280.00'), Decimal('5.50'), Decimal('45.00'), Decimal('65.00')),
            ('Puno - Juliaca', 'Puno', 'Juliaca', Decimal('45.00'), Decimal('1.00'), Decimal('10.00'), Decimal('15.00')),
            ('Juliaca - Puno', 'Juliaca', 'Puno', Decimal('45.00'), Decimal('1.00'), Decimal('10.00'), Decimal('15.00')),
            ('Cusco - Juliaca', 'Cusco', 'Juliaca', Decimal('345.00'), Decimal('7.00'), Decimal('55.00'), Decimal('80.00')),
            ('Juliaca - Cusco', 'Juliaca', 'Cusco', Decimal('345.00'), Decimal('7.00'), Decimal('55.00'), Decimal('80.00')),
            ('Arequipa - Puno', 'Arequipa', 'Puno', Decimal('300.00'), Decimal('6.00'), Decimal('50.00'), Decimal('70.00')),
            ('Puno - Arequipa', 'Puno', 'Arequipa', Decimal('300.00'), Decimal('6.00'), Decimal('50.00'), Decimal('70.00')),
            ('Lima - Juliaca', 'Lima', 'Juliaca', Decimal('1300.00'), Decimal('22.00'), Decimal('120.00'), Decimal('180.00')),
        ]

        rutas = []
        for nombre, origen, destino, distancia, duracion, precio_normal, precio_cama in rutas_data:
            ruta, _ = Ruta.objects.get_or_create(
                origen=origen,
                destino=destino,
                defaults={
                    'nombre': nombre,
                    'distancia_km': distancia,
                    'duracion_horas': duracion,
                    'activo': True,
                }
            )
            rutas.append(ruta)
            Tarifa.objects.get_or_create(ruta=ruta, tipo_asiento='normal', defaults={'precio': precio_normal})
            Tarifa.objects.get_or_create(ruta=ruta, tipo_asiento='semi-cama', defaults={'precio': precio_normal + Decimal('10.00')})
            Tarifa.objects.get_or_create(ruta=ruta, tipo_asiento='cama', defaults={'precio': precio_cama})

        ahora = timezone.now().replace(minute=0, second=0, microsecond=0)
        horarios = [8, 14, 20]
        creados = 0
        for idx, ruta in enumerate(rutas):
            for dia in range(0, 5):
                hora = horarios[(idx + dia) % len(horarios)]
                salida = (ahora + timedelta(days=dia)).replace(hour=hora)
                llegada = salida + timedelta(hours=float(ruta.duracion_horas))
                bus = buses[(idx + dia) % len(buses)]
                viaje, created_viaje = Viaje.objects.get_or_create(
                    ruta=ruta,
                    bus=bus,
                    fecha_salida=salida,
                    defaults={
                        'fecha_llegada': llegada,
                        'estado': 'programado',
                        'observacion': 'Viaje cargado automáticamente',
                    }
                )
                if created_viaje:
                    creados += 1
                    self.crear_asientos(viaje, bus)

        self.stdout.write(self.style.SUCCESS(f'Datos iniciales cargados. Viajes nuevos: {creados}'))

    def crear_asientos(self, viaje, bus):
        capacidad = bus.capacidad_total
        pisos = bus.num_pisos
        por_piso = capacidad // pisos
        contador = 1
        for piso in range(1, pisos + 1):
            filas = max(1, por_piso // 4)
            for fila in range(1, filas + 1):
                for columna in range(1, 5):
                    if contador > capacidad:
                        return
                    tipo = 'cama' if piso == 1 and bus.nivel_servicio in ['premium', 'ejecutivo'] else bus.tipo_asiento
                    Asiento.objects.get_or_create(
                        viaje=viaje,
                        codigo=f'{piso}-{contador:02d}',
                        defaults={
                            'piso': piso,
                            'fila': fila,
                            'columna': columna,
                            'tipo': tipo,
                            'estado': 'disponible',
                        }
                    )
                    contador += 1
