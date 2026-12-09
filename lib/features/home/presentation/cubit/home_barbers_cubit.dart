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
    _subscription?.cancel();
    emit(const HomeBarbersLoading());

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
      },
      onError: (Object error) => emit(
        HomeBarbersError('Não foi possível carregar as barbearias: $error'),
      ),
    );
  }

  @override
  Future<void> close() {
    LocationService.instance.currentLocation.removeListener(_onLocationChanged);
    _subscription?.cancel();
    return super.close();
  }
}
