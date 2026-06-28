from django.db import models


class Bus(models.Model):
    ESTADOS = [
        ('activo', 'Activo'),
        ('mantenimiento', 'Mantenimiento'),
        ('inactivo', 'Inactivo'),
    ]

    placa = models.CharField(max_length=20, unique=True)
    modelo = models.CharField(max_length=80)
    anio = models.PositiveIntegerField(default=2024)
    num_pisos = models.PositiveIntegerField(default=1)
    capacidad_total = models.PositiveIntegerField(default=40)
    tiene_wifi = models.BooleanField(default=True)
    tiene_tv = models.BooleanField(default=True)
    tiene_usb = models.BooleanField(default=False)
    tiene_bano = models.BooleanField(default=True)
    tiene_aire = models.BooleanField(default=False)
    tipo_asiento = models.CharField(max_length=30, default='semi-cama')
    nivel_servicio = models.CharField(max_length=30, default='ejecutivo')
    estado = models.CharField(max_length=20, choices=ESTADOS, default='activo')

    def __str__(self):
        return f'{self.placa} - {self.modelo}'
