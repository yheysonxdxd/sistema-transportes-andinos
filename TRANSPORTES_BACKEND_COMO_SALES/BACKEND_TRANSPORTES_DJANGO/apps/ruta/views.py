from rest_framework import viewsets
from apps.ruta.models import Ruta, Tarifa
from apps.ruta.serializers import RutaReadSerializer, RutaWriteSerializer, TarifaSerializer


class RutaViewSet(viewsets.ModelViewSet):
    queryset = Ruta.objects.prefetch_related('tarifas').all().order_by('origen', 'destino')

    def get_serializer_class(self):
        if self.action in ['list', 'retrieve']:
            return RutaReadSerializer
        return RutaWriteSerializer


class TarifaViewSet(viewsets.ModelViewSet):
    queryset = Tarifa.objects.select_related('ruta').all().order_by('ruta_id')
    serializer_class = TarifaSerializer
