from rest_framework import authentication, exceptions
from rest_framework_simplejwt.tokens import AccessToken
from apps.usuario.models import Usuario


class UsuarioJWTAuthentication(authentication.BaseAuthentication):
    def authenticate(self, request):
        auth_header = request.headers.get('Authorization', '')

        if not auth_header.startswith('Bearer '):
            return None

        token = auth_header.replace('Bearer ', '').strip()

        try:
            access_token = AccessToken(token)
            usuario_id = access_token.get('usuario_id')
        except Exception:
            raise exceptions.AuthenticationFailed('Token inválido o vencido')

        if not usuario_id:
            raise exceptions.AuthenticationFailed('Token sin usuario')

        try:
            usuario = Usuario.objects.get(id=usuario_id, activo=True)
        except Usuario.DoesNotExist:
            raise exceptions.AuthenticationFailed('Usuario no encontrado o inactivo')

        return (usuario, token)