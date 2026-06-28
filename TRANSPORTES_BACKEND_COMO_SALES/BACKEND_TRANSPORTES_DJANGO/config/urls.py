from django.contrib import admin
from django.urls import path, include

from apps.viaje.views import ViajesDisponiblesAPIView, AsientosViajeAPIView
from apps.reserva.views import SeleccionarAsientoAPIView
from apps.pago.views import ProcesarPagoAPIView, ProcesarPagoMultipleAPIView

urlpatterns = [
    path('admin/', admin.site.urls),

    # Rutas compatibles con la app móvil Flutter
    path('api/auth/', include('apps.usuario.urls')),

    path('api/viajes', ViajesDisponiblesAPIView.as_view(), name='api-viajes'),
    path('api/viajes/', ViajesDisponiblesAPIView.as_view(), name='api-viajes-slash'),

    path('api/asientos/<int:viaje_id>', AsientosViajeAPIView.as_view(), name='api-asientos'),
    path('api/asientos/<int:viaje_id>/', AsientosViajeAPIView.as_view(), name='api-asientos-slash'),

    path('api/asientos/seleccionar', SeleccionarAsientoAPIView.as_view(), name='api-seleccionar-asiento'),
    path('api/asientos/seleccionar/', SeleccionarAsientoAPIView.as_view(), name='api-seleccionar-asiento-slash'),

    path('api/pagos', ProcesarPagoAPIView.as_view(), name='api-pagos'),
    path('api/pagos/', ProcesarPagoAPIView.as_view(), name='api-pagos-slash'),

    # NUEVO: pago de varios pasajes con una sola persona
    path('api/pagos/multiple', ProcesarPagoMultipleAPIView.as_view(), name='api-pagos-multiple'),
    path('api/pagos/multiple/', ProcesarPagoMultipleAPIView.as_view(), name='api-pagos-multiple-slash'),

    # CRUD administrativo estilo sales_api-main
    path('api/usuarios/', include('apps.usuario.urls_admin')),
    path('api/rutas/', include('apps.ruta.urls')),
    path('api/buses/', include('apps.bus.urls')),
    path('api/viajes-admin/', include('apps.viaje.urls')),
    path('api/reservas/', include('apps.reserva.urls')),
    path('api/pagos-admin/', include('apps.pago.urls')),
]
