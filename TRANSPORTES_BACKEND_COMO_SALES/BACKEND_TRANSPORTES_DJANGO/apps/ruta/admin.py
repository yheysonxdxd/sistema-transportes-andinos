from django.contrib import admin
from apps.ruta.models import Ruta, Tarifa


class TarifaInline(admin.TabularInline):
    model = Tarifa
    extra = 1


@admin.register(Ruta)
class RutaAdmin(admin.ModelAdmin):
    list_display = ('id', 'origen', 'destino', 'distancia_km', 'duracion_horas', 'activo')
    search_fields = ('origen', 'destino', 'nombre')
    inlines = [TarifaInline]


@admin.register(Tarifa)
class TarifaAdmin(admin.ModelAdmin):
    list_display = ('id', 'ruta', 'tipo_asiento', 'precio')
