from django.utils import timezone
from rest_framework import serializers

from apps.bus.serializers import BusSerializer
from apps.ruta.serializers import RutaReadSerializer
from apps.viaje.models import Viaje, Asiento


class AsientoSerializer(serializers.ModelSerializer):
    class Meta:
        model = Asiento
        fields = ['id', 'codigo', 'piso', 'fila', 'columna', 'tipo', 'estado', 'expira_en']


class ViajeReadSerializer(serializers.ModelSerializer):
    ruta_id = serializers.IntegerField(source='ruta.id', read_only=True)
    bus_id = serializers.IntegerField(source='bus.id', read_only=True)
    ruta = RutaReadSerializer(read_only=True)
    bus = BusSerializer(read_only=True)
    asientos_disponibles = serializers.SerializerMethodField()

    class Meta:
        model = Viaje
        fields = [
            'id', 'ruta_id', 'bus_id', 'fecha_salida', 'fecha_llegada',
            'estado', 'ruta', 'bus', 'asientos_disponibles'
        ]

    def get_asientos_disponibles(self, obj):
        ahora = timezone.now()
        return obj.asientos.filter(estado__in=['disponible', 'liberado']).count() + obj.asientos.filter(estado='reservado', expira_en__lt=ahora).count()


class ViajeWriteSerializer(serializers.ModelSerializer):
    class Meta:
        model = Viaje
        fields = '__all__'


class AsientosViajeSerializer(serializers.Serializer):
    viaje = ViajeReadSerializer()
    asientos = AsientoSerializer(many=True)
