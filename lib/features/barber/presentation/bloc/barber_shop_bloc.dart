import 'dart:async';

import 'package:barber_flow/features/barber/domain/entities/barber_profile_entity.dart';
import 'package:barber_flow/features/barber/domain/usecases/get_my_barber_shop.dart';
import 'package:barber_flow/features/barber/domain/usecases/save_barber_shop.dart';
import 'package:barber_flow/features/barber/domain/usecases/toggle_shop_open_status.dart';
import 'package:barber_flow/features/barber/domain/usecases/watch_my_barber_shop.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_shop_event.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_shop_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

@injectable
class BarberShopBloc extends Bloc<BarberShopEvent, BarberShopState> {
  final GetMyBarberShop _getMyBarberShop;
  final SaveBarberShop _saveBarberShop;
  final ToggleShopOpenStatus _toggleShopOpenStatus;
  final WatchMyBarberShop? _watchMyBarberShop;

  StreamSubscription<BarberProfileEntity?>? _shopSubscription;

  BarberShopBloc(
    this._getMyBarberShop,
    this._saveBarberShop,
    this._toggleShopOpenStatus, [
    this._watchMyBarberShop,
  ]) : super(const BarberShopInitial()) {
    on<LoadMyBarberShopEvent>(_onLoadMyBarberShop);
    on<RefreshMyBarberShopEvent>(_onRefreshMyBarberShop);
    on<SaveBarberShopEvent>(_onSaveBarberShop);
    on<ToggleShopOpenStatusEvent>(_onToggleShopOpenStatus);
    on<BarberShopStreamUpdatedEvent>(_onStreamUpdated);
    on<ResetBarberShopEvent>(_onReset);
  }

  void _subscribeToShop(String ownerId) {
    final watch = _watchMyBarberShop;
    if (watch == null) return;
    _shopSubscription?.cancel();
    _shopSubscription = watch(ownerId).listen(
      (profile) {
        if (!isClosed) {
          add(BarberShopStreamUpdatedEvent(profile));
        }
      },
      onError: (_) {},
    );
  }

  Future<void> refresh(String ownerId) {
    final completer = Completer<void>();
    add(RefreshMyBarberShopEvent(ownerId, completer: completer));
    return completer.future.timeout(
      const Duration(seconds: 4),
      onTimeout: () {},
    );
  }

  Future<void> _onLoadMyBarberShop(
    LoadMyBarberShopEvent event,
    Emitter<BarberShopState> emit,
  ) async {
    emit(const BarberShopLoading());

    final result = await _getMyBarberShop(event.ownerId);

    result.fold(
      (failure) => emit(BarberShopError(failure.message)),
      (profile) {
        if (profile == null || !profile.onboardingCompleted) {
          emit(const BarberShopNeedsOnboarding());
        } else {
          emit(BarberShopLoaded(profile));
        }
        _subscribeToShop(event.ownerId);
      },
    );
  }

  Future<void> _onRefreshMyBarberShop(
    RefreshMyBarberShopEvent event,
    Emitter<BarberShopState> emit,
  ) async {
    try {
      final result = await _getMyBarberShop(event.ownerId);
      result.fold(
        (failure) {
          final current = state;
          if (current is BarberShopLoaded) {
            emit(current.copyWith(actionError: failure.message));
          } else {
            emit(BarberShopError(failure.message));
          }
        },
        (profile) {
          if (profile == null || !profile.onboardingCompleted) {
            emit(const BarberShopNeedsOnboarding());
          } else {
            emit(BarberShopLoaded(profile));
          }
        },
      );
    } finally {
      if (event.completer != null && !event.completer!.isCompleted) {
        event.completer!.complete();
      }
    }
  }

  Future<void> _onSaveBarberShop(
    SaveBarberShopEvent event,
    Emitter<BarberShopState> emit,
  ) async {
    final currentState = state;

    if (currentState is BarberShopLoaded) {
      emit(currentState.copyWith(isSaving: true, clearFeedback: true));
    } else {
      emit(const BarberShopNeedsOnboarding(isSaving: true));
    }

    final result = await _saveBarberShop(event.profile);

    result.fold(
      (failure) {
        if (currentState is BarberShopLoaded) {
          emit(
            currentState.copyWith(
              isSaving: false,
              actionError: failure.message,
            ),
          );
        } else {
          emit(
            BarberShopNeedsOnboarding(
              isSaving: false,
              actionError: failure.message,
            ),
          );
        }
      },
      (savedProfile) {
        emit(
          BarberShopLoaded(
            savedProfile,
            actionSuccessMessage:
                event.successMessage ?? 'Barbearia salva com sucesso!',
          ),
        );
      },
    );
  }

  Future<void> _onToggleShopOpenStatus(
    ToggleShopOpenStatusEvent event,
    Emitter<BarberShopState> emit,
  ) async {
    final currentState = state;
    if (currentState is! BarberShopLoaded) return;

    emit(currentState.copyWith(isTogglingStatus: true, clearFeedback: true));

    final result = await _toggleShopOpenStatus(
      ToggleShopOpenStatusParams(ownerId: event.ownerId, isOpen: event.isOpen),
    );

    result.fold(
      (failure) => emit(
        currentState.copyWith(
          isTogglingStatus: false,
          actionError: failure.message,
        ),
      ),
      (updatedProfile) => emit(
        BarberShopLoaded(
          updatedProfile,
          actionSuccessMessage: updatedProfile.isOpen
              ? 'Barbearia aberta para atendimentos'
              : 'Barbearia fechada no momento',
        ),
      ),
    );
  }

  void _onStreamUpdated(
    BarberShopStreamUpdatedEvent event,
    Emitter<BarberShopState> emit,
  ) {
    final current = state;
    if (current is BarberShopLoaded &&
        (current.isSaving || current.isTogglingStatus)) {
      return;
    }

    final profile = event.profile;
    if (profile == null || !profile.onboardingCompleted) {
      if (current is! BarberShopNeedsOnboarding) {
        emit(const BarberShopNeedsOnboarding());
      }
      return;
    }

    if (current is BarberShopLoaded && current.profile == profile) {
      return;
    }
    emit(BarberShopLoaded(profile));
  }

  void _onReset(ResetBarberShopEvent event, Emitter<BarberShopState> emit) {
    _shopSubscription?.cancel();
    _shopSubscription = null;
    emit(const BarberShopInitial());
  }

  @override
  Future<void> close() {
    _shopSubscription?.cancel();
    return super.close();
  }
}
