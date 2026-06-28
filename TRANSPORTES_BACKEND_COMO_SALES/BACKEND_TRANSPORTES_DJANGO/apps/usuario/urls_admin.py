from rest_framework.routers import DefaultRouter
from apps.usuario.views import UsuarioViewSet

router = DefaultRouter()
router.register(r'usuarios', UsuarioViewSet)

urlpatterns = router.urls
