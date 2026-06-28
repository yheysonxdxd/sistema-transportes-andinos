from rest_framework import viewsets
from apps.bus.models import Bus
from apps.bus.serializers import BusSerializer


class BusViewSet(viewsets.ModelViewSet):
    queryset = Bus.objects.all().order_by('placa')
    serializer_class = BusSerializer
