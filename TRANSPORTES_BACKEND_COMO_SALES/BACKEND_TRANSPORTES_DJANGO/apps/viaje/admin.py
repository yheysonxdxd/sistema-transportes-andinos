from django.contrib import admin
from apps.viaje.models import Viaje, Asiento


class AsientoInline(admin.TabularInline):
    model = Asiento
    extra = 0


@admin.register(Viaje)
class ViajeAdmin(admin.ModelAdmin):
    list_display = ('id', 'ruta', 'bus', 'fecha_salida', 'fecha_llegada', 'estado')
    list_filter = ('estado', 'ruta__origen', 'ruta__destino')
    search_fields = ('ruta__origen', 'ruta__destino', 'bus__placa')
    inlines = [AsientoInline]


@admin.register(Asiento)
class AsientoAdmin(admin.ModelAdmin):
    list_display = ('id', 'viaje', 'codigo', 'piso', 'fila', 'columna', 'tipo', 'estado')
    list_filter = ('estado', 'tipo', 'piso')
