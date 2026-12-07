import 'package:barber_flow/features/barber/domain/entities/barber_profile_entity.dart';
import 'package:equatable/equatable.dart';

sealed class BarberShopState extends Equatable {
  const BarberShopState();

  @override
  List<Object?> get props => [];
}

class BarberShopInitial extends BarberShopState {
  const BarberShopInitial();
}

class BarberShopLoading extends BarberShopState {
  const BarberShopLoading();
}

class BarberShopNeedsOnboarding extends BarberShopState {
  final bool isSaving;
  final String? actionError;

  const BarberShopNeedsOnboarding({
    this.isSaving = false,
    this.actionError,
  });

  @override
  List<Object?> get props => [isSaving, actionError];
}

class BarberShopLoaded extends BarberShopState {
  final BarberProfileEntity profile;
  final bool isSaving;
  final bool isTogglingStatus;
  final String? actionError;
  final String? actionSuccessMessage;

  const BarberShopLoaded(
    this.profile, {
    this.isSaving = false,
    this.isTogglingStatus = false,
    this.actionError,
    this.actionSuccessMessage,
  });

  BarberShopLoaded copyWith({
    BarberProfileEntity? profile,
    bool? isSaving,
    bool? isTogglingStatus,
    String? actionError,
    String? actionSuccessMessage,
    bool clearFeedback = false,
  }) {
    return BarberShopLoaded(
      profile ?? this.profile,
      isSaving: isSaving ?? this.isSaving,
      isTogglingStatus: isTogglingStatus ?? this.isTogglingStatus,
      actionError: clearFeedback ? null : (actionError ?? this.actionError),
      actionSuccessMessage: clearFeedback
          ? null
          : (actionSuccessMessage ?? this.actionSuccessMessage),
    );
  }

  @override
  List<Object?> get props => [
    profile,
    isSaving,
    isTogglingStatus,
    actionError,
    actionSuccessMessage,
  ];
}

class BarberShopError extends BarberShopState {
  final String message;

  const BarberShopError(this.message);

  @override
  List<Object?> get props => [message];
}
