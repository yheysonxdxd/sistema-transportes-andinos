from django.urls import path
from apps.usuario.views import LoginAPIView

urlpatterns = [
    path('login', LoginAPIView.as_view(), name='login'),
    path('login/', LoginAPIView.as_view(), name='login-slash'),
]
