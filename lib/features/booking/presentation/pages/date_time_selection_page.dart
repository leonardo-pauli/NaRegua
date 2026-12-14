import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:barber_flow/core/di/injection_container.dart';
import 'package:barber_flow/core/presentation/widgets/app_refresh_indicator.dart';
import 'package:barber_flow/core/services/notification_service.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/features/barber/domain/entities/appointment_entity.dart';
import 'package:barber_flow/features/barber/domain/usecases/reschedule_appointment.dart';
import 'package:barber_flow/features/barber/domain/usecases/watch_barber_appointments.dart';
import 'package:barber_flow/features/booking/domain/entities/booking_entity.dart';
import 'package:barber_flow/features/booking/domain/utils/slot_availability.dart';
import 'package:barber_flow/features/booking/presentation/state/booking_state.dart';
import 'package:barber_flow/features/home/domain/entities/barber_shop.dart';
import 'package:barber_flow/features/home/presentation/cubit/home_barbers_cubit.dart';

class DateTimeSelectionPage extends StatefulWidget {
  final BookingEntity booking;
  final bool isRescheduling;
  final Stream<List<AppointmentEntity>>? appointmentsStream;

  const DateTimeSelectionPage({
    super.key,
    required this.booking,
    this.isRescheduling = false,
    this.appointmentsStream,
  });

  @override
  State<DateTimeSelectionPage> createState() => _DateTimeSelectionPageState();
}

class _DateTimeSelectionPageState extends State<DateTimeSelectionPage> {
  late DateTime _selectedDate;
  String? _selectedTime;
  StreamSubscription<List<AppointmentEntity>>? _appointmentsSub;
  List<AppointmentEntity> _shopAppointments = const [];

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final initial = widget.booking.selectedDate;
    if (initial != null && !initial.isBefore(today)) {
      _selectedDate = initial;
    } else {
      _selectedDate = today;
    }

    final initialTime = widget.booking.selectedTime;
    final initialDaySlots = widget.booking.barberShop.slotsForDate(
      _selectedDate,
    );
    if (initialTime != null && initialDaySlots.contains(initialTime)) {
      _selectedTime = initialTime;
    }

    _subscribeToAppointments();
  }

  BarberShop _resolveShop([BuildContext? ctx]) {
    final targetContext = ctx ?? (mounted ? context : null);
    if (targetContext != null) {
      try {
        final state = ctx != null
            ? ctx.watch<HomeBarbersCubit>().state
            : targetContext.read<HomeBarbersCubit>().state;
        if (state is HomeBarbersLoaded) {
          for (final shop in state.shops) {
            if (shop.id == widget.booking.barberShop.id) return shop;
          }
        }
      } catch (_) {
        // HomeBarbersCubit may not be provided in isolated widget tests.
      }
    }
    return widget.booking.barberShop;
  }

  Future<void> _subscribeToAppointments() {
    _appointmentsSub?.cancel();
    final stream = widget.appointmentsStream ??
        (sl.isRegistered<WatchBarberAppointments>()
            ? sl<WatchBarberAppointments>()(widget.booking.barberShop.id)
            : null);

    if (stream == null) return Future<void>.value();

    final completer = Completer<void>();

    _appointmentsSub = stream.listen(
      (appointments) {
        if (!mounted) return;
        setState(() {
          _shopAppointments = appointments;
          if (_selectedTime != null &&
              _unavailableSlotsFor(_resolveShop()).contains(_selectedTime)) {
            _selectedTime = null;
          }
        });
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

  Future<void> _onRefresh() async {
    final tasks = <Future<void>>[_subscribeToAppointments()];
    try {
      tasks.add(context.read<HomeBarbersCubit>().refresh());
    } catch (_) {
      // Isolated test fallback.
    }
    await Future.wait(tasks);
  }

  @override
  void dispose() {
    _appointmentsSub?.cancel();
    super.dispose();
  }

  List<String> _daySlotsFor(BarberShop shop) =>
      shop.slotsForDate(_selectedDate);

  Set<String> _unavailableSlotsFor(BarberShop shop) {
    return SlotAvailability.getUnavailableSlots(
      allSlots: _daySlotsFor(shop),
      selectedDate: _selectedDate,
      requestedDurationMinutes: widget.booking.totalDurationMinutes,
      appointments: _shopAppointments,
      timeBlocks: shop.timeBlocks,
      isSoloBarber: shop.isSoloBarber,
      selectedProfessionalName: widget.booking.anyBarber
          ? null
          : widget.booking.selectedBarber?.name,
      teamMemberNames: shop.team.map((m) => m.name).toList(),
      ignoreAppointmentId: widget.isRescheduling ? widget.booking.id : null,
    );
  }

  Future<void> _onNext() async {
    if (_selectedTime == null) return;

    if (widget.isRescheduling) {
      if (sl.isRegistered<RescheduleAppointment>()) {
        final result = await sl<RescheduleAppointment>()(
          RescheduleAppointmentParams(
            appointmentId: widget.booking.id,
            newDate: _selectedDate,
            newTime: _selectedTime!,
          ),
        );
        if (!mounted) return;
        final error = result.fold<String?>((f) => f.message, (_) => null);
        if (error != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(error), backgroundColor: Colors.red.shade700),
          );
          return;
        }
      }

      bookingStore.rescheduleBooking(
        bookingId: widget.booking.id,
        newDate: _selectedDate,
        newTime: _selectedTime!,
      );
      await NotificationService.instance.scheduleAppointmentReminder(
        appointmentId: widget.booking.id,
        barberShopName: widget.booking.barberShop.name,
        scheduledDate: _selectedDate,
        scheduledTime: _selectedTime!,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Agendamento remarcado com sucesso!')),
      );
      Navigator.pop(context, true);
      return;
    }

    widget.booking.selectedDate = _selectedDate;
    widget.booking.selectedTime = _selectedTime;
    Navigator.pushNamed(context, '/booking_payment', arguments: widget.booking);
  }

  @override
  Widget build(BuildContext context) {
    final shop = _resolveShop(context);
    final availableTimes = _daySlotsFor(shop);
    final isClosedDay = !shop.isOpenOnDate(_selectedDate);
    final unavailableSlots = _unavailableSlotsFor(shop);
    final effectiveSelectedTime =
        (_selectedTime != null && !unavailableSlots.contains(_selectedTime))
            ? _selectedTime
            : null;
    final hasAnyAvailable = availableTimes.any(
      (t) => !unavailableSlots.contains(t),
    );
    final totalSteps = shop.isSoloBarber ? 3 : 4;
    final currentStep = shop.isSoloBarber ? 2 : 3;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          children: [
            Text(
              widget.isRescheduling
                  ? 'Remarcar Horário'
                  : 'Escolha Data e Hora',
              style: const TextStyle(
                color: Colors.black,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (!widget.isRescheduling)
              Text(
                'Passo $currentStep de $totalSteps • Duração: ${widget.booking.formattedTotalDuration}',
                style: TextStyle(
                  color: Colors.grey[500],
                  fontSize: 12,
                  fontWeight: FontWeight.normal,
                ),
              ),
          ],
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: AppRefreshIndicator(
              onRefresh: _onRefresh,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Data',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkNavy,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey[200]!),
                    ),
                    child: CalendarDatePicker(
                      initialDate: _selectedDate,
                      firstDate: DateTime(
                        DateTime.now().year,
                        DateTime.now().month,
                        DateTime.now().day,
                      ),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                      onDateChanged: (date) {
                        setState(() {
                          _selectedDate = date;
                          _selectedTime = null;
                        });
                      },
                    ),
                  ),
                  const SizedBox(height: 32),
                  const Text(
                    'Horários Disponíveis',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkNavy,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (!hasAnyAvailable)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.orange.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.orange.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Text(
                          isClosedDay
                              ? 'A barbearia está fechada neste dia. Selecione outra data.'
                              : 'Nenhum horário disponível nesta data. Tente selecionar outro dia.',
                          style: TextStyle(
                            color: Colors.orange.shade900,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: availableTimes.map((time) {
                      final isUnavailable = unavailableSlots.contains(time);
                      final isSelected =
                          !isUnavailable && effectiveSelectedTime == time;
                      return Material(
                        color: isUnavailable
                            ? Colors.grey[100]
                            : isSelected
                            ? AppColors.darkNavy
                            : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        child: InkWell(
                          onTap: isUnavailable
                              ? null
                              : () {
                                  setState(() {
                                    _selectedTime = time;
                                  });
                                },
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            width: 80,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isUnavailable
                                    ? Colors.grey[200]!
                                    : isSelected
                                    ? AppColors.darkNavy
                                    : Colors.grey[300]!,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              time,
                              style: TextStyle(
                                color: isUnavailable
                                    ? Colors.grey[400]
                                    : isSelected
                                    ? Colors.white
                                    : AppColors.darkNavy,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.w500,
                                decoration: isUnavailable
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: effectiveSelectedTime == null ? null : _onNext,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.darkNavy,
                  disabledBackgroundColor: Colors.grey[300],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(
                  widget.isRescheduling
                      ? 'Confirmar Novo Horário'
                      : 'Continuar',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
