from django.db import transaction
from django.utils import timezone
from django.utils.crypto import get_random_string
from rest_framework import status, viewsets
from rest_framework.response import Response
from rest_framework.views import APIView

from apps.pago.models import Pago
from apps.pago.serializers import PagoReadSerializer, PagoWriteSerializer
from apps.reserva.models import Reserva
from apps.ruta.models import Tarifa


class ProcesarPagoAPIView(APIView):
    @transaction.atomic
    def post(self, request):
        reserva_id = request.data.get('reserva_id')
        metodo = request.data.get('metodo')
        monto = request.data.get('monto')
        datos_pasajero = request.data.get('datos_pasajero') or {}

        if not reserva_id or not metodo or monto is None:
            return Response(
                {'message': 'Debe enviar reserva_id, metodo y monto'},
                status=status.HTTP_400_BAD_REQUEST
            )

        try:
            reserva = Reserva.objects.select_for_update().select_related('asiento').get(id=reserva_id)
        except Reserva.DoesNotExist:
            return Response(
                {'message': 'Reserva no encontrada'},
                status=status.HTTP_404_NOT_FOUND
            )

        if reserva.estado == 'confirmada':
            pago_existente = reserva.pagos.order_by('-id').first()
            if pago_existente:
                return Response({
                    'pago_id': pago_existente.id,
                    'reserva_id': reserva.id,
                    'estado': pago_existente.estado,
                    'metodo': pago_existente.metodo,
                    'monto': pago_existente.monto,
                }, status=status.HTTP_200_OK)

        reserva.pasajero_nombre = datos_pasajero.get('nombre', '')
        reserva.pasajero_dni = datos_pasajero.get('dni', '')
        reserva.pasajero_email = datos_pasajero.get('email', '')
        reserva.pasajero_telefono = datos_pasajero.get('telefono', '')
        reserva.estado = 'confirmada'
        reserva.save()

        asiento = reserva.asiento
        asiento.estado = 'ocupado'
        asiento.expira_en = None
        asiento.save(update_fields=['estado', 'expira_en'])

        pago = Pago.objects.create(
            reserva=reserva,
            metodo=metodo,
            monto=monto,
            estado='confirmado',
            codigo_operacion=f'OP-{get_random_string(8).upper()}',
        )

        return Response({
            'pago_id': pago.id,
            'reserva_id': reserva.id,
            'estado': pago.estado,
            'metodo': pago.metodo,
            'monto': pago.monto,
        }, status=status.HTTP_201_CREATED)


class ProcesarPagoMultipleAPIView(APIView):
    @transaction.atomic
    def post(self, request):
        reserva_ids = request.data.get('reserva_ids') or []
        metodo = request.data.get('metodo')
        datos_pasajero = request.data.get('datos_pasajero') or {}

        if not reserva_ids or not isinstance(reserva_ids, list):
            return Response(
                {'message': 'Debe enviar reserva_ids como lista'},
                status=status.HTTP_400_BAD_REQUEST
            )

        if not metodo:
            return Response(
                {'message': 'Debe enviar el metodo de pago'},
                status=status.HTTP_400_BAD_REQUEST
            )

        reservas = list(
            Reserva.objects
            .select_for_update()
            .select_related('viaje', 'viaje__ruta', 'asiento')
            .filter(id__in=reserva_ids)
        )

        if len(reservas) != len(set(reserva_ids)):
            return Response(
                {'message': 'Una o mas reservas no existen'},
                status=status.HTTP_404_NOT_FOUND
            )

        viaje_id = reservas[0].viaje_id

        for reserva in reservas:
            if reserva.viaje_id != viaje_id:
                return Response(
                    {'message': 'Todas las reservas deben ser del mismo viaje'},
                    status=status.HTTP_400_BAD_REQUEST
                )

            if reserva.estado == 'confirmada':
                return Response(
                    {'message': f'La reserva {reserva.id} ya esta confirmada'},
                    status=status.HTTP_409_CONFLICT
                )

            if reserva.expira_en and reserva.expira_en < timezone.now():
                return Response(
                    {'message': f'La reserva {reserva.id} ya vencio'},
                    status=status.HTTP_409_CONFLICT
                )

        codigo_operacion = f'OP-{get_random_string(8).upper()}'
        pagos_creados = []
        total = 0

        for reserva in reservas:
            tarifa = Tarifa.objects.filter(
                ruta=reserva.viaje.ruta,
                tipo_asiento=reserva.asiento.tipo
            ).first()

            precio = tarifa.precio if tarifa else 0
            total += precio

            reserva.pasajero_nombre = datos_pasajero.get('nombre', '')
            reserva.pasajero_dni = datos_pasajero.get('dni', '')
            reserva.pasajero_email = datos_pasajero.get('email', '')
            reserva.pasajero_telefono = datos_pasajero.get('telefono', '')
            reserva.estado = 'confirmada'
            reserva.save()

            asiento = reserva.asiento
            asiento.estado = 'ocupado'
            asiento.expira_en = None
            asiento.save(update_fields=['estado', 'expira_en'])

            pago = Pago.objects.create(
                reserva=reserva,
                metodo=metodo,
                monto=precio,
                estado='confirmado',
                codigo_operacion=codigo_operacion,
            )

            pagos_creados.append({
                'pago_id': pago.id,
                'reserva_id': reserva.id,
                'asiento': reserva.asiento.codigo,
                'monto': pago.monto,
            })

        return Response({
            'message': 'Compra multiple realizada correctamente',
            'codigo_operacion': codigo_operacion,
            'comprador': {
                'nombre': datos_pasajero.get('nombre', ''),
                'dni': datos_pasajero.get('dni', ''),
                'email': datos_pasajero.get('email', ''),
                'telefono': datos_pasajero.get('telefono', ''),
            },
            'cantidad_asientos': len(reservas),
            'total': total,
            'pagos': pagos_creados,
        }, status=status.HTTP_201_CREATED)


class PagoViewSet(viewsets.ModelViewSet):
    queryset = Pago.objects.select_related(
        'reserva',
        'reserva__viaje',
        'reserva__asiento'
    ).all().order_by('-id')

    def get_serializer_class(self):
        if self.action in ['list', 'retrieve']:
            return PagoReadSerializer
        return PagoWriteSerializer