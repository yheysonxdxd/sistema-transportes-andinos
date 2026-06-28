from datetime import datetime
from django.db.models import Q
from django.utils import timezone
from rest_framework import status, viewsets
from rest_framework.response import Response
from rest_framework.views import APIView

from apps.viaje.models import Viaje, Asiento
from apps.viaje.serializers import ViajeReadSerializer, ViajeWriteSerializer, AsientoSerializer


def liberar_reservas_vencidas(viaje=None):
    ahora = timezone.now()
    queryset = Asiento.objects.filter(estado='reservado', expira_en__lt=ahora)
    if viaje is not None:
        queryset = queryset.filter(viaje=viaje)
    queryset.update(estado='disponible', expira_en=None)


class ViajesDisponiblesAPIView(APIView):
    def get(self, request):
        liberar_reservas_vencidas()

        origen = request.query_params.get('origen')
        destino = request.query_params.get('destino')
        fecha = request.query_params.get('fecha')

        viajes = Viaje.objects.select_related('ruta', 'bus').prefetch_related('ruta__tarifas', 'asientos').filter(
            estado='programado'
        ).order_by('fecha_salida')

        if origen:
            viajes = viajes.filter(ruta__origen__icontains=origen.strip())
        if destino:
            viajes = viajes.filter(ruta__destino__icontains=destino.strip())
        if fecha:
            try:
                fecha_obj = datetime.strptime(fecha, '%Y-%m-%d').date()
                viajes = viajes.filter(fecha_salida__date=fecha_obj)
            except ValueError:
                pass

        return Response(ViajeReadSerializer(viajes, many=True).data)


class AsientosViajeAPIView(APIView):
    def get(self, request, viaje_id):
        try:
            viaje = Viaje.objects.select_related('ruta', 'bus').prefetch_related('ruta__tarifas', 'asientos').get(id=viaje_id)
        except Viaje.DoesNotExist:
            return Response({'message': 'Viaje no encontrado'}, status=status.HTTP_404_NOT_FOUND)
        liberar_reservas_vencidas(viaje)
        asientos = viaje.asientos.all().order_by('piso', 'fila', 'columna')
        return Response({
            'viaje': ViajeReadSerializer(viaje).data,
            'asientos': AsientoSerializer(asientos, many=True).data,
        })


class ViajeViewSet(viewsets.ModelViewSet):
    queryset = Viaje.objects.select_related('ruta', 'bus').prefetch_related('ruta__tarifas', 'asientos').all().order_by('-fecha_salida')

    def get_serializer_class(self):
        if self.action in ['list', 'retrieve']:
            return ViajeReadSerializer
        return ViajeWriteSerializer


class AsientoViewSet(viewsets.ModelViewSet):
    queryset = Asiento.objects.select_related('viaje', 'viaje__ruta').all()
    serializer_class = AsientoSerializer
