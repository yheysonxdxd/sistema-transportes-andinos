from rest_framework.routers import DefaultRouter
from apps.bus.views import BusViewSet

router = DefaultRouter()
router.register(r'buses', BusViewSet)

urlpatterns = router.urls
