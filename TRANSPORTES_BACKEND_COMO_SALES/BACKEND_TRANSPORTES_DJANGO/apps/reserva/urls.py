from rest_framework.routers import DefaultRouter
from apps.reserva.views import ReservaViewSet

router = DefaultRouter()
router.register(r'reservas', ReservaViewSet)

urlpatterns = router.urls
