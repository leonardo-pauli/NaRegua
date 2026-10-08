import 'package:flutter/foundation.dart';
import 'package:barber_flow/features/booking/domain/entities/booking_entity.dart';

final ValueNotifier<BookingEntity?> activeBookingNotifier =
    ValueNotifier<BookingEntity?>(null);
