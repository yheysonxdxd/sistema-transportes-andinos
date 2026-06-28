from django.db import models


class Ruta(models.Model):
    nombre = models.CharField(max_length=120)
    origen = models.CharField(max_length=80)
    destino = models.CharField(max_length=80)
    distancia_km = models.DecimalField(max_digits=8, decimal_places=2, default=0)
    duracion_horas = models.DecimalField(max_digits=5, decimal_places=2, default=0)
    activo = models.BooleanField(default=True)

    class Meta:
        unique_together = ('origen', 'destino')

    def __str__(self):
        return f'{self.origen} → {self.destino}'


class Tarifa(models.Model):
    TIPOS_ASIENTO = [
        ('normal', 'Normal'),
        ('semi-cama', 'Semi cama'),
        ('cama', 'Cama'),
    ]

    ruta = models.ForeignKey(Ruta, on_delete=models.CASCADE, related_name='tarifas')
    tipo_asiento = models.CharField(max_length=20, choices=TIPOS_ASIENTO, default='normal')
    precio = models.DecimalField(max_digits=8, decimal_places=2)

    class Meta:
        unique_together = ('ruta', 'tipo_asiento')

    def __str__(self):
        return f'{self.ruta} - {self.tipo_asiento}: S/ {self.precio}'
