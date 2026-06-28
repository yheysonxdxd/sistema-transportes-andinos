from rest_framework.routers import DefaultRouter
from apps.ruta.views import RutaViewSet, TarifaViewSet

router = DefaultRouter()
router.register(r'rutas', RutaViewSet)
router.register(r'tarifas', TarifaViewSet)

urlpatterns = router.urls
