from rest_framework import serializers
from apps.reserva.models import Reserva
from apps.viaje.serializers import AsientoSerializer, ViajeReadSerializer


class ReservaReadSerializer(serializers.ModelSerializer):
    viaje = ViajeReadSerializer(read_only=True)
    asiento = AsientoSerializer(read_only=True)

    class Meta:
        model = Reserva
        fields = '__all__'


class ReservaWriteSerializer(serializers.ModelSerializer):
    class Meta:
        model = Reserva
        fields = '__all__'
