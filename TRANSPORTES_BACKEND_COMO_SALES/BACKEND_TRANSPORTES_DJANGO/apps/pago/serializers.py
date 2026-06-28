from rest_framework import serializers
from apps.pago.models import Pago
from apps.reserva.serializers import ReservaReadSerializer


class PagoReadSerializer(serializers.ModelSerializer):
    reserva = ReservaReadSerializer(read_only=True)
    reserva_id = serializers.IntegerField(source='reserva.id', read_only=True)

    class Meta:
        model = Pago
        fields = ['id', 'reserva_id', 'reserva', 'metodo', 'monto', 'estado', 'codigo_operacion', 'creado_en']


class PagoWriteSerializer(serializers.ModelSerializer):
    class Meta:
        model = Pago
        fields = '__all__'
