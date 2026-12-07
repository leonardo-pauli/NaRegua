import 'package:barber_flow/features/barber/domain/entities/appointment_entity.dart';
import 'package:barber_flow/features/booking/domain/entities/booking_entity.dart';
import 'package:barber_flow/features/home/data/models/barber_shop_model.dart';
import 'package:barber_flow/features/home/domain/entities/barber_service.dart';
import 'package:barber_flow/features/home/domain/entities/barber_shop.dart';
import 'package:barber_flow/features/home/domain/entities/team_member.dart';

class AppointmentToBookingMapper {
  AppointmentToBookingMapper._();

  static BookingEntity toBooking(
    AppointmentEntity appointment, {
    List<BarberShop> knownShops = const [],
  }) {
    final matchedShop = knownShops
        .where((shop) => shop.id == appointment.barberShopId)
        .firstOrNull;

    final shop =
        matchedShop ??
        BarberShop(
          id: appointment.barberShopId,
          name: appointment.barberShopName.isNotEmpty
              ? appointment.barberShopName
              : 'Barbearia',
          subtitle: 'Barbearia',
          imageUrl: BarberShopModel.defaultCoverImage,
          address: 'Consulte detalhes na barbearia',
          distance: 'Próximo',
          rating: 5.0,
          reviewsCount: 0,
          isOpen: true,
          aboutText: '',
          weekdayHours: '09:00 - 19:00',
          weekendHours: 'Sáb: 09:00 - 17:00',
          isSoloBarber: true,
          team: const [],
          services: const [],
          reviews: const [],
          availableTimeSlots: const [
            '09:00',
            '10:00',
            '11:00',
            '14:00',
            '15:00',
            '16:00',
            '17:00',
          ],
        );

    final summaryService = BarberService(
      id: 'appt_srv_${appointment.id}',
      name: appointment.servicesSummary.isNotEmpty
          ? appointment.servicesSummary
          : 'Serviço agendado',
      description: '',
      price: appointment.totalPrice,
      durationMinutes: appointment.totalDurationMinutes > 0
          ? appointment.totalDurationMinutes
          : 30,
      imageUrl: BarberShopModel.defaultServiceImage,
    );

    final isAnyBarber =
        appointment.professionalName.toLowerCase() == 'primeiro disponível';

    TeamMember? selectedBarber;
    if (!isAnyBarber && appointment.professionalName.isNotEmpty) {
      selectedBarber = shop.team
          .where((m) => m.name == appointment.professionalName)
          .firstOrNull;
    }

    return BookingEntity(
      id: appointment.id,
      barberShop: shop,
      selectedServices: [summaryService],
      selectedBarber: selectedBarber,
      anyBarber: isAnyBarber,
      selectedDate: appointment.scheduledDate,
      selectedTime: appointment.scheduledTime,
      paymentMethod: appointment.paymentMethod,
      notes: appointment.notes.isEmpty ? null : appointment.notes,
      status: appointment.status,
    );
  }
}
