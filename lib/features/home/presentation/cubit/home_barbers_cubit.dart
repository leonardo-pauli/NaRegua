import 'dart:async';

import 'package:barber_flow/core/services/location_service.dart';
import 'package:barber_flow/features/home/domain/entities/barber_shop.dart';
import 'package:barber_flow/features/home/domain/usecases/watch_published_barbers.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

sealed class HomeBarbersState extends Equatable {
  const HomeBarbersState();

  @override
  List<Object?> get props => [];
}

class HomeBarbersLoading extends HomeBarbersState {
  const HomeBarbersLoading();
}

class HomeBarbersLoaded extends HomeBarbersState {
  final List<BarberShop> shops;

  const HomeBarbersLoaded(this.shops);

  @override
  List<Object?> get props => [shops];
}

class HomeBarbersError extends HomeBarbersState {
  final String message;

  const HomeBarbersError(this.message);

  @override
  List<Object?> get props => [message];
}

@injectable
class HomeBarbersCubit extends Cubit<HomeBarbersState> {
  final WatchPublishedBarbers _watchPublishedBarbers;
  StreamSubscription<List<BarberShop>>? _subscription;
  List<BarberShop> _rawShops = const [];

  HomeBarbersCubit(this._watchPublishedBarbers)
    : super(const HomeBarbersLoading()) {
    LocationService.instance.currentLocation.addListener(_onLocationChanged);
  }

  void _onLocationChanged() {
    if (state is HomeBarbersLoaded) {
      emit(
        HomeBarbersLoaded(
          LocationService.applyRealDistances(
            _rawShops,
            LocationService.instance.currentLocation.value,
          ),
        ),
      );
    }
  }

  void startWatching() {
    _subscribe(showLoading: true);
  }

  /// Re-subscribes to barbershops without flashing a full-screen loading state
  /// when shops are already displayed, returning once fresh data arrives.
  Future<void> refresh() {
    return _subscribe(showLoading: state is! HomeBarbersLoaded);
  }

  Future<void> _subscribe({required bool showLoading}) {
    _subscription?.cancel();
    if (showLoading) {
      emit(const HomeBarbersLoading());
    }

    final completer = Completer<void>();

    _subscription = _watchPublishedBarbers().listen(
      (shops) {
        _rawShops = shops;
        emit(
          HomeBarbersLoaded(
            LocationService.applyRealDistances(
              shops,
              LocationService.instance.currentLocation.value,
            ),
          ),
        );
        if (!completer.isCompleted) {
          completer.complete();
        }
      },
      onError: (Object error) {
        emit(
          HomeBarbersError('Não foi possível carregar as barbearias: $error'),
        );
        if (!completer.isCompleted) {
          completer.complete();
        }
      },
    );

    return completer.future.timeout(
      const Duration(seconds: 4),
      onTimeout: () {},
    );
  }

  @override
  Future<void> close() {
    LocationService.instance.currentLocation.removeListener(_onLocationChanged);
    _subscription?.cancel();
    return super.close();
  }
}
