from django.db import models
from apps.reserva.models import Reserva


class Pago(models.Model):
    METODOS = [
        ('yape', 'Yape'),
        ('plin', 'Plin'),
        ('culqi', 'Tarjeta / Culqi'),
        ('efectivo', 'Efectivo'),
    ]
    ESTADOS = [
        ('pendiente', 'Pendiente'),
        ('confirmado', 'Confirmado'),
        ('rechazado', 'Rechazado'),
    ]

    reserva = models.ForeignKey(Reserva, on_delete=models.PROTECT, related_name='pagos')
    metodo = models.CharField(max_length=20, choices=METODOS)
    monto = models.DecimalField(max_digits=8, decimal_places=2)
    estado = models.CharField(max_length=20, choices=ESTADOS, default='confirmado')
    codigo_operacion = models.CharField(max_length=60, blank=True, default='')
    creado_en = models.DateTimeField(auto_now_add=True)

    def __str__(self):
        return f'Pago #{self.id} - Reserva #{self.reserva_id}'
