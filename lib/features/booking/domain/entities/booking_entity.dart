import 'package:barber_flow/features/home/domain/entities/barber_shop.dart';
import 'package:barber_flow/features/home/domain/entities/barber_service.dart';
import 'package:barber_flow/features/home/domain/entities/team_member.dart';

class BookingEntity {
  final BarberShop barberShop;
  BarberService? selectedService;
  TeamMember? selectedBarber;
  DateTime? selectedDate;
  String? selectedTime;
  String paymentMethod;

  BookingEntity({
    required this.barberShop,
    this.selectedService,
    this.selectedBarber,
    this.selectedDate,
    this.selectedTime,
    this.paymentMethod = 'app',
  });
}
