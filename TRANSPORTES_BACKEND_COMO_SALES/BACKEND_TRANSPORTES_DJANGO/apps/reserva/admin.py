from django.contrib import admin
from apps.reserva.models import Reserva


@admin.register(Reserva)
class ReservaAdmin(admin.ModelAdmin):
    list_display = ('id', 'viaje', 'asiento', 'pasajero_nombre', 'pasajero_dni', 'estado', 'creado_en')
    search_fields = ('pasajero_nombre', 'pasajero_dni', 'asiento__codigo')
    list_filter = ('estado',)
