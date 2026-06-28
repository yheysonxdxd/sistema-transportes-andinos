from django.db import models
from apps.bus.models import Bus
from apps.ruta.models import Ruta


class Viaje(models.Model):
    ESTADOS = [
        ('programado', 'Programado'),
        ('en_ruta', 'En ruta'),
        ('finalizado', 'Finalizado'),
        ('cancelado', 'Cancelado'),
    ]

    ruta = models.ForeignKey(Ruta, on_delete=models.PROTECT, related_name='viajes')
    bus = models.ForeignKey(Bus, on_delete=models.PROTECT, related_name='viajes')
    fecha_salida = models.DateTimeField()
    fecha_llegada = models.DateTimeField()
    estado = models.CharField(max_length=20, choices=ESTADOS, default='programado')
    observacion = models.TextField(blank=True, default='')

    def __str__(self):
        return f'{self.ruta} - {self.fecha_salida:%d/%m/%Y %H:%M}'


class Asiento(models.Model):
    ESTADOS = [
        ('disponible', 'Disponible'),
        ('reservado', 'Reservado'),
        ('ocupado', 'Ocupado'),
        ('liberado', 'Liberado'),
    ]

    viaje = models.ForeignKey(Viaje, on_delete=models.CASCADE, related_name='asientos')
    codigo = models.CharField(max_length=20)
    piso = models.PositiveIntegerField(default=1)
    fila = models.PositiveIntegerField(default=1)
    columna = models.PositiveIntegerField(default=1)
    tipo = models.CharField(max_length=20, default='normal')
    estado = models.CharField(max_length=20, choices=ESTADOS, default='disponible')
    expira_en = models.DateTimeField(null=True, blank=True)

    class Meta:
        unique_together = ('viaje', 'codigo')
        ordering = ['piso', 'fila', 'columna']

    def __str__(self):
        return f'{self.codigo} - {self.viaje}'
