import 'dart:async';

import 'package:barber_flow/features/barber/domain/entities/barber_profile_entity.dart';

sealed class BarberShopEvent {
  const BarberShopEvent();
}

class LoadMyBarberShopEvent extends BarberShopEvent {
  final String ownerId;

  const LoadMyBarberShopEvent(this.ownerId);
}

class RefreshMyBarberShopEvent extends BarberShopEvent {
  final String ownerId;
  final Completer<void>? completer;

  const RefreshMyBarberShopEvent(this.ownerId, {this.completer});
}

class SaveBarberShopEvent extends BarberShopEvent {
  final BarberProfileEntity profile;
  final String? successMessage;

  const SaveBarberShopEvent(this.profile, {this.successMessage});
}

class ToggleShopOpenStatusEvent extends BarberShopEvent {
  final String ownerId;
  final bool isOpen;

  const ToggleShopOpenStatusEvent({
    required this.ownerId,
    required this.isOpen,
  });
}

class ResetBarberShopEvent extends BarberShopEvent {
  const ResetBarberShopEvent();
}

class BarberShopStreamUpdatedEvent extends BarberShopEvent {
  final BarberProfileEntity? profile;

  const BarberShopStreamUpdatedEvent(this.profile);
}
