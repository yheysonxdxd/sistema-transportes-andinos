from django.contrib import admin
from apps.bus.models import Bus


@admin.register(Bus)
class BusAdmin(admin.ModelAdmin):
    list_display = ('id', 'placa', 'modelo', 'anio', 'num_pisos', 'capacidad_total', 'estado')
    search_fields = ('placa', 'modelo')
    list_filter = ('estado', 'nivel_servicio')
