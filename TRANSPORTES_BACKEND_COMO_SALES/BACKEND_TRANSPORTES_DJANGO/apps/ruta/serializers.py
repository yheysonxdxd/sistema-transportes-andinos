from rest_framework import serializers
from apps.ruta.models import Ruta, Tarifa


class TarifaSerializer(serializers.ModelSerializer):
    class Meta:
        model = Tarifa
        fields = '__all__'


class TarifaNestedSerializer(serializers.ModelSerializer):
    class Meta:
        model = Tarifa
        fields = ['id', 'tipo_asiento', 'precio']


class RutaReadSerializer(serializers.ModelSerializer):
    tarifas = TarifaNestedSerializer(many=True, read_only=True)

    class Meta:
        model = Ruta
        fields = ['id', 'nombre', 'origen', 'destino', 'distancia_km', 'duracion_horas', 'activo', 'tarifas']


class RutaWriteSerializer(serializers.ModelSerializer):
    class Meta:
        model = Ruta
        fields = '__all__'
