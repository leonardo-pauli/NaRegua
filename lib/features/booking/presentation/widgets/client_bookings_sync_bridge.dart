import 'dart:async';

import 'package:barber_flow/core/di/injection_container.dart';
import 'package:barber_flow/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:barber_flow/features/auth/presentation/bloc/auth_state.dart';
import 'package:barber_flow/features/barber/domain/entities/appointment_entity.dart';
import 'package:barber_flow/features/barber/domain/usecases/watch_client_appointments.dart';
import 'package:barber_flow/features/booking/data/mappers/appointment_to_booking_mapper.dart';
import 'package:barber_flow/features/booking/presentation/state/booking_state.dart';
import 'package:barber_flow/features/home/domain/entities/barber_shop.dart';
import 'package:barber_flow/features/home/presentation/cubit/home_barbers_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ClientBookingsSyncBridge extends StatefulWidget {
  final Widget child;

  const ClientBookingsSyncBridge({super.key, required this.child});

  @override
  State<ClientBookingsSyncBridge> createState() =>
      _ClientBookingsSyncBridgeState();
}

class _ClientBookingsSyncBridgeState extends State<ClientBookingsSyncBridge> {
  StreamSubscription<List<AppointmentEntity>>? _subscription;
  String? _activeClientId;
  List<AppointmentEntity> _latestAppointments = const [];

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  void _syncForAuth(AuthState authState) {
    if (authState is AuthSuccess && authState.user.role != 'barber') {
      final uid = authState.user.uid;
      if (_activeClientId == uid) return;
      _activeClientId = uid;
      _subscription?.cancel();

      if (!sl.isRegistered<WatchClientAppointments>()) return;

      _subscription = sl<WatchClientAppointments>()(uid).listen(
        (appointments) {
          _latestAppointments = appointments;
          _publishToStore();
        },
        onError: (_) {},
      );
    } else if (authState is AuthUnauthenticated ||
        (authState is AuthSuccess && authState.user.role == 'barber')) {
      _activeClientId = null;
      _latestAppointments = const [];
      _subscription?.cancel();
      _subscription = null;
      bookingStore.clear();
    }
  }

  void _publishToStore() {
    if (!mounted) return;
    final barbersState = context.read<HomeBarbersCubit>().state;
    final knownShops = barbersState is HomeBarbersLoaded
        ? barbersState.shops
        : const <BarberShop>[];

    final bookings = _latestAppointments
        .map(
          (a) => AppointmentToBookingMapper.toBooking(
            a,
            knownShops: knownShops,
          ),
        )
        .toList();
    bookingStore.replaceAll(bookings);
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<AuthBloc, AuthState>(
          listener: (_, state) => _syncForAuth(state),
        ),
        BlocListener<HomeBarbersCubit, HomeBarbersState>(
          listener: (_, state) {
            if (state is HomeBarbersLoaded && _latestAppointments.isNotEmpty) {
              _publishToStore();
            }
          },
        ),
      ],
      child: widget.child,
    );
  }
}
