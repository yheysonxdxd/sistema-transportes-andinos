from django.urls import path
from rest_framework.routers import DefaultRouter

from apps.pago.views import (
    PagoViewSet,
    ProcesarPagoMultipleAPIView,
)

router = DefaultRouter()
router.register(r'pagos', PagoViewSet, basename='pagos')

urlpatterns = [
    path(
        'pagos/multiple',
        ProcesarPagoMultipleAPIView.as_view(),
        name='pagos-multiple'
    ),
    path(
        'pagos/multiple/',
        ProcesarPagoMultipleAPIView.as_view(),
        name='pagos-multiple-slash'
    ),
]

urlpatterns += router.urls