from datetime import timedelta
from django.db import transaction
from django.utils import timezone
from rest_framework import status, viewsets
from rest_framework.response import Response
from rest_framework.views import APIView

from apps.reserva.models import Reserva
from apps.reserva.serializers import ReservaReadSerializer, ReservaWriteSerializer
from apps.viaje.models import Viaje, Asiento


class SeleccionarAsientoAPIView(APIView):
    @transaction.atomic
    def post(self, request):
        viaje_id = request.data.get('viaje_id')
        asiento_id = request.data.get('asiento_id')

        if not viaje_id or not asiento_id:
            return Response({'message': 'Debe enviar viaje_id y asiento_id'}, status=status.HTTP_400_BAD_REQUEST)

        try:
            viaje = Viaje.objects.get(id=viaje_id, estado='programado')
            asiento = Asiento.objects.select_for_update().get(id=asiento_id, viaje=viaje)
        except (Viaje.DoesNotExist, Asiento.DoesNotExist):
            return Response({'message': 'Viaje o asiento no encontrado'}, status=status.HTTP_404_NOT_FOUND)

        ahora = timezone.now()
        if asiento.estado == 'reservado' and asiento.expira_en and asiento.expira_en < ahora:
            asiento.estado = 'disponible'
            asiento.expira_en = None
            asiento.save(update_fields=['estado', 'expira_en'])

        if asiento.estado not in ['disponible', 'liberado']:
            return Response({'message': 'El asiento ya no está disponible'}, status=status.HTTP_409_CONFLICT)

        expira_en = ahora + timedelta(minutes=15)
        reserva = Reserva.objects.create(
            viaje=viaje,
            asiento=asiento,
            estado='pendiente',
            expira_en=expira_en,
        )

        asiento.estado = 'reservado'
        asiento.expira_en = expira_en
        asiento.save(update_fields=['estado', 'expira_en'])

        return Response({
            'reserva_id': reserva.id,
            'expira_en': expira_en,
        }, status=status.HTTP_201_CREATED)


class ReservaViewSet(viewsets.ModelViewSet):
    queryset = Reserva.objects.select_related('viaje', 'viaje__ruta', 'viaje__bus', 'asiento').all().order_by('-id')

    def get_serializer_class(self):
        if self.action in ['list', 'retrieve']:
            return ReservaReadSerializer
        return ReservaWriteSerializer
