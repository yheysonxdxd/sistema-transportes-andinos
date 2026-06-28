from rest_framework.routers import DefaultRouter
from apps.viaje.views import ViajeViewSet, AsientoViewSet

router = DefaultRouter()
router.register(r'viajes', ViajeViewSet)
router.register(r'asientos', AsientoViewSet)

urlpatterns = router.urls
