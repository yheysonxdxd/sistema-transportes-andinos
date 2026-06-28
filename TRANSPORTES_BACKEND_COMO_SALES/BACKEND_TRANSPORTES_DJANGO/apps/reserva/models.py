from django.db import models
from apps.viaje.models import Viaje, Asiento


class Reserva(models.Model):
    ESTADOS = [
        ('pendiente', 'Pendiente'),
        ('confirmada', 'Confirmada'),
        ('cancelada', 'Cancelada'),
        ('vencida', 'Vencida'),
    ]

    viaje = models.ForeignKey(Viaje, on_delete=models.PROTECT, related_name='reservas')
    asiento = models.ForeignKey(Asiento, on_delete=models.PROTECT, related_name='reservas')
    pasajero_nombre = models.CharField(max_length=120, blank=True, default='')
    pasajero_dni = models.CharField(max_length=20, blank=True, default='')
    pasajero_email = models.EmailField(blank=True, default='')
    pasajero_telefono = models.CharField(max_length=30, blank=True, default='')
    estado = models.CharField(max_length=20, choices=ESTADOS, default='pendiente')
    expira_en = models.DateTimeField(null=True, blank=True)
    creado_en = models.DateTimeField(auto_now_add=True)

    def __str__(self):
        return f'Reserva #{self.id} - {self.viaje} - {self.asiento.codigo}'
