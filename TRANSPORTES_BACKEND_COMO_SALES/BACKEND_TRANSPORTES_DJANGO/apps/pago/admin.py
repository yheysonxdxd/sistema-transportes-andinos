from django.contrib import admin
from apps.pago.models import Pago


@admin.register(Pago)
class PagoAdmin(admin.ModelAdmin):
    list_display = ('id', 'reserva', 'metodo', 'monto', 'estado', 'codigo_operacion', 'creado_en')
    search_fields = ('codigo_operacion', 'reserva__pasajero_nombre', 'reserva__pasajero_dni')
    list_filter = ('metodo', 'estado')
