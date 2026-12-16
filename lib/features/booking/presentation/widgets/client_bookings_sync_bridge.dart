import 'dart:async';

import 'package:barber_flow/core/di/injection_container.dart';
import 'package:barber_flow/core/routes/app_router.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:barber_flow/features/auth/presentation/bloc/auth_state.dart';
import 'package:barber_flow/features/barber/domain/entities/appointment_entity.dart';
import 'package:barber_flow/features/barber/domain/usecases/update_appointment_status.dart';
import 'package:barber_flow/features/barber/domain/usecases/watch_client_appointments.dart';
import 'package:barber_flow/features/booking/data/mappers/appointment_to_booking_mapper.dart';
import 'package:barber_flow/features/booking/data/services/review_service.dart';
import 'package:barber_flow/features/booking/domain/entities/booking_entity.dart';
import 'package:barber_flow/features/booking/domain/utils/post_service_review_checker.dart';
import 'package:barber_flow/features/booking/presentation/state/booking_state.dart';
import 'package:barber_flow/features/booking/presentation/widgets/post_service_review_sheet.dart';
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

class _ClientBookingsSyncBridgeState extends State<ClientBookingsSyncBridge>
    with WidgetsBindingObserver {
  StreamSubscription<List<AppointmentEntity>>? _subscription;
  Timer? _nextReviewTimer;
  Timer? _statusTimer;
  String? _activeClientId;
  String _activeClientName = '';
  String _activeClientPhotoUrl = '';
  List<AppointmentEntity> _latestAppointments = const [];
  final Set<String> _handledReviewAppointmentIds = <String>{};
  final Map<String, BookingStatus> _syncedClientAutoStatuses = {};
  bool _isShowingReviewSheet = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    bookingStore.attachRefreshHandler(_refreshClientBookings);
  }

  @override
  void dispose() {
    bookingStore.attachRefreshHandler(null);
    WidgetsBinding.instance.removeObserver(this);
    _statusTimer?.cancel();
    _nextReviewTimer?.cancel();
    _subscription?.cancel();
    super.dispose();
  }

  void _startStatusTimer() {
    _statusTimer?.cancel();
    if (WidgetsBinding.instance.runtimeType.toString().contains('Test')) {
      return;
    }
    _statusTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (!mounted || _activeClientId == null || _latestAppointments.isEmpty) {
        return;
      }
      final hasTrackable = _latestAppointments.any(
        (a) =>
            a.status == BookingStatus.confirmed ||
            a.status == BookingStatus.inProgress,
      );
      if (hasTrackable) {
        _publishToStore();
        _evaluatePostServiceReviews();
      }
    });
  }

  Future<void> _refreshClientBookings() {
    final uid = _activeClientId;
    if (uid == null || !sl.isRegistered<WatchClientAppointments>()) {
      return Future<void>.value();
    }

    final completer = Completer<void>();
    _subscription?.cancel();
    _subscription = sl<WatchClientAppointments>()(uid).listen(
      (appointments) {
        _latestAppointments = appointments;
        _publishToStore();
        _evaluatePostServiceReviews();
        if (!completer.isCompleted) {
          completer.complete();
        }
      },
      onError: (_) {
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
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _activeClientId != null) {
      _publishToStore();
      _evaluatePostServiceReviews();
    }
  }

  void _syncForAuth(AuthState authState) {
    if (authState is AuthSuccess && authState.user.role != 'barber') {
      final uid = authState.user.uid;
      _activeClientName = authState.user.name;
      _activeClientPhotoUrl = authState.user.photoUrl ?? '';
      if (_activeClientId == uid) return;
      _activeClientId = uid;
      _handledReviewAppointmentIds.clear();
      _syncedClientAutoStatuses.clear();
      _nextReviewTimer?.cancel();
      _subscription?.cancel();
      _startStatusTimer();

      if (!sl.isRegistered<WatchClientAppointments>()) return;

      _subscription = sl<WatchClientAppointments>()(uid).listen(
        (appointments) {
          _latestAppointments = appointments;
          _publishToStore();
          _evaluatePostServiceReviews();
        },
        onError: (_) {},
      );
    } else if (authState is AuthUnauthenticated ||
        (authState is AuthSuccess && authState.user.role == 'barber')) {
      _activeClientId = null;
      _activeClientName = '';
      _activeClientPhotoUrl = '';
      _latestAppointments = const [];
      _handledReviewAppointmentIds.clear();
      _syncedClientAutoStatuses.clear();
      _statusTimer?.cancel();
      _statusTimer = null;
      _nextReviewTimer?.cancel();
      _nextReviewTimer = null;
      _subscription?.cancel();
      _subscription = null;
      bookingStore.clear();
    }
  }

  void _publishToStore() {
    if (!mounted) return;
    final now = DateTime.now();
    final barbersState = context.read<HomeBarbersCubit>().state;
    final knownShops = barbersState is HomeBarbersLoaded
        ? barbersState.shops
        : const <BarberShop>[];

    final resolvedAppointments = _latestAppointments.map((a) {
      final resolved = a.effectiveStatus(now);
      if (resolved != a.status && _syncedClientAutoStatuses[a.id] != resolved) {
        _syncedClientAutoStatuses[a.id] = resolved;
        if (sl.isRegistered<UpdateAppointmentStatus>()) {
          unawaited(
            sl<UpdateAppointmentStatus>()(
              UpdateAppointmentStatusParams(
                appointmentId: a.id,
                status: resolved,
              ),
            ),
          );
        }
      }
      return resolved == a.status ? a : a.copyWith(status: resolved);
    }).toList();

    final bookings = resolvedAppointments
        .map(
          (a) => AppointmentToBookingMapper.toBooking(
            a,
            knownShops: knownShops,
          ),
        )
        .toList();
    bookingStore.replaceAll(bookings);
  }

  void _evaluatePostServiceReviews() {
    if (!mounted || _activeClientId == null) return;

    final now = DateTime.now();
    _scheduleNextReviewTimer(now);

    if (_isShowingReviewSheet) return;

    final pending = PostServiceReviewChecker.findLatestPendingReview(
      _latestAppointments
          .where((a) => !_handledReviewAppointmentIds.contains(a.id))
          .toList(),
      now: now,
    );
    if (pending == null) return;

    _handledReviewAppointmentIds.add(pending.id);
    _isShowingReviewSheet = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _presentReviewSheet(pending);
    });
  }

  void _scheduleNextReviewTimer(DateTime now) {
    _nextReviewTimer?.cancel();
    _nextReviewTimer = null;

    final delay = PostServiceReviewChecker.timeUntilNextReview(
      _latestAppointments
          .where((a) => !_handledReviewAppointmentIds.contains(a.id))
          .toList(),
      now: now,
    );
    if (delay == null || delay > const Duration(hours: 24)) return;

    _nextReviewTimer = Timer(delay, () {
      if (mounted) {
        _evaluatePostServiceReviews();
      }
    });
  }

  Future<void> _presentReviewSheet(AppointmentEntity appointment) async {
    final navContext = AppRouter.navigatorKey.currentContext;
    if (!mounted || navContext == null) {
      _isShowingReviewSheet = false;
      _handledReviewAppointmentIds.remove(appointment.id);
      return;
    }

    try {
      final submitted = await showModalBottomSheet<bool>(
        context: navContext,
        isScrollControlled: true,
        backgroundColor: navContext.palette.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        builder: (_) => PostServiceReviewSheet(
          appointment: appointment,
          onSubmit: (rating, comment) => ReviewService.instance.submitReview(
            appointment: appointment,
            rating: rating,
            comment: comment,
            authorName: _activeClientName,
            authorImageUrl: _activeClientPhotoUrl,
          ),
        ),
      );

      if (submitted == true) {
        if (navContext.mounted) {
          ScaffoldMessenger.of(navContext).showSnackBar(
            const SnackBar(
              content: Text('Obrigado pela sua avaliação!'),
            ),
          );
        }
      } else {
        await ReviewService.instance.dismissReview(appointment.id);
      }
    } catch (_) {
      // Ignore transient UI/network errors so the app remains responsive.
    } finally {
      _isShowingReviewSheet = false;
    }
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
