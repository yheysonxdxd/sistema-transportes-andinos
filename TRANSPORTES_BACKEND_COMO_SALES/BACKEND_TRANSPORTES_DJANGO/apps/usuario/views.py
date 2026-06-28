from rest_framework import status, viewsets
from rest_framework.permissions import AllowAny
from rest_framework.response import Response
from rest_framework.views import APIView
from rest_framework_simplejwt.tokens import RefreshToken

from apps.usuario.models import Usuario
from apps.usuario.serializers import LoginSerializer, UsuarioSerializer, UsuarioWriteSerializer


class LoginAPIView(APIView):
    permission_classes = [AllowAny]

    def post(self, request):
        serializer = LoginSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)

        email = serializer.validated_data['email']
        password = serializer.validated_data['password']

        try:
            usuario = Usuario.objects.get(email=email, activo=True)
        except Usuario.DoesNotExist:
            return Response(
                {'message': 'Usuario o contraseña incorrectos'},
                status=status.HTTP_401_UNAUTHORIZED
            )

        if not usuario.check_password(password):
            return Response(
                {'message': 'Usuario o contraseña incorrectos'},
                status=status.HTTP_401_UNAUTHORIZED
            )

        refresh = RefreshToken()
        refresh['usuario_id'] = usuario.id
        refresh['email'] = usuario.email
        refresh['rol'] = usuario.rol

        access = refresh.access_token

        return Response({
            'access': str(access),
            'refresh': str(refresh),
            'token': str(access),
            'usuario': UsuarioSerializer(usuario).data,
        }, status=status.HTTP_200_OK)


class UsuarioViewSet(viewsets.ModelViewSet):
    queryset = Usuario.objects.all().order_by('id')

    def get_serializer_class(self):
        if self.action in ['create', 'update', 'partial_update']:
            return UsuarioWriteSerializer
        return UsuarioSerializer