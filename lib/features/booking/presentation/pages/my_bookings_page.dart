import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:barber_flow/core/di/injection_container.dart';
import 'package:barber_flow/core/presentation/responsive/responsive_layout.dart';
import 'package:barber_flow/core/presentation/widgets/app_refresh_indicator.dart';
import 'package:barber_flow/core/services/notification_service.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/features/barber/domain/usecases/update_appointment_status.dart';
import 'package:barber_flow/features/booking/domain/entities/booking_entity.dart';
import 'package:barber_flow/features/booking/presentation/state/booking_state.dart';
import 'package:barber_flow/features/booking/presentation/widgets/active_booking_tab_content.dart';
import 'package:barber_flow/features/booking/presentation/widgets/empty_bookings_view.dart';
import 'package:barber_flow/features/home/presentation/cubit/home_barbers_cubit.dart';

class MyBookingsPage extends StatefulWidget {
  final bool showBackButton;

  const MyBookingsPage({super.key, this.showBackButton = true});

  @override
  State<MyBookingsPage> createState() => _MyBookingsPageState();
}

class _MyBookingsPageState extends State<MyBookingsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _onCancel(BuildContext context, BookingEntity booking) {
    final minHours = booking.barberShop.cancellationPolicyHours;
    if (!booking.canCancelWithPolicy(DateTime.now())) {
      showDialog(
        context: context,
        builder: (dialogContext) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text('Prazo de cancelamento encerrado'),
          content: Text(
            'Esta barbearia exige cancelamento com pelo menos ${minHours}h de antecedência. Entre em contato pelo WhatsApp para avisar o barbeiro.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Entendi'),
            ),
          ],
        ),
      );
      return;
    }

    final policyHint = minHours > 0
        ? ' Cancelamento gratuito até ${minHours}h antes do horário.'
        : '';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Cancelar Agendamento'),
        content: Text(
          'Tem certeza de que deseja cancelar este agendamento?$policyHint',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Não', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () async {
              bookingStore.cancelBooking(booking.id);
              Navigator.pop(context);
              await NotificationService.instance.cancelAppointmentReminder(
                booking.id,
              );
              if (sl.isRegistered<UpdateAppointmentStatus>()) {
                await sl<UpdateAppointmentStatus>()(
                  UpdateAppointmentStatusParams(
                    appointmentId: booking.id,
                    status: BookingStatus.cancelled,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              elevation: 0,
              minimumSize: const Size(0, 44),
              padding: const EdgeInsets.symmetric(horizontal: 16),
            ),
            child: const Text(
              'Sim, Cancelar',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _onReschedule(BuildContext context, BookingEntity booking) {
    final minHours = booking.barberShop.cancellationPolicyHours;
    if (!booking.canRescheduleWithPolicy(DateTime.now())) {
      showDialog(
        context: context,
        builder: (dialogContext) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text('Prazo para remarcar encerrado'),
          content: Text(
            'Esta barbearia exige alteração ou cancelamento com pelo menos ${minHours}h de antecedência. Entre em contato pelo WhatsApp para avisar o barbeiro.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Entendi'),
            ),
          ],
        ),
      );
      return;
    }

    Navigator.pushNamed(
      context,
      '/booking_reschedule',
      arguments: booking,
    );
  }

  void _onBookAgain(BuildContext context, BookingEntity booking) {
    final rebooking = booking.copyForRebooking();
    Navigator.pushNamed(
      context,
      '/booking_date_time',
      arguments: rebooking,
    );
  }

  Future<void> _onRefresh(BuildContext context) async {
    final tasks = <Future<void>>[bookingStore.refresh()];
    try {
      tasks.add(context.read<HomeBarbersCubit>().refresh());
    } catch (_) {
      // HomeBarbersCubit may not be provided in isolated widget tests.
    }
    await Future.wait(tasks);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final canPop = widget.showBackButton && Navigator.canPop(context);
    final isDesktopWeb = ResponsiveLayout.isDesktopWeb(context);
    final hideShellAppBar = isDesktopWeb && !canPop;

    final tabSwitcher = Container(
      height: 46,
      width: isDesktopWeb ? 300 : null,
      decoration: BoxDecoration(
        color: palette.surfaceElevated,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: palette.border),
      ),
      child: TabBar(
        controller: _tabController,
        indicator: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          color: palette.surface,
          boxShadow: [
            BoxShadow(
              color: palette.cardShadow,
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        labelColor: palette.textPrimary,
        unselectedLabelColor: palette.textSecondary,
        labelStyle: const TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 14,
        ),
        unselectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.w500,
          fontSize: 14,
        ),
        dividerColor: Colors.transparent,
        padding: const EdgeInsets.all(4),
        tabs: const [
          Tab(text: 'Ativos'),
          Tab(text: 'Histórico'),
        ],
      ),
    );

    return Scaffold(
      backgroundColor: palette.scaffold,
      appBar: hideShellAppBar
          ? null
          : AppBar(
              backgroundColor: AppColors.darkNavy,
              elevation: 0,
              automaticallyImplyLeading: false,
              leading: canPop
                  ? IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    )
                  : null,
              title: const Text(
                'Meus Agendamentos',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              centerTitle: false,
              actions: const [
                Padding(
                  padding: EdgeInsets.only(right: 16.0),
                  child: Row(
                    children: [
                      Icon(Icons.content_cut, color: Colors.white, size: 20),
                      SizedBox(width: 6),
                      Text(
                        'Na Régua',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
      body: WebContentContainer(
        maxWidth: isDesktopWeb ? 1120 : 920,
        child: Column(
          children: [
            if (isDesktopWeb)
              Padding(
                padding: const EdgeInsets.fromLTRB(28, 28, 28, 16),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Meus Agendamentos',
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              color: palette.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Acompanhe seus horários marcados e o histórico de cortes.',
                            style: TextStyle(
                              fontSize: 14,
                              color: palette.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    tabSwitcher,
                  ],
                ),
              )
            else
              Container(
                color: palette.scaffold,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 18,
                ),
                child: tabSwitcher,
              ),
            Expanded(
              child: ValueListenableBuilder<List<BookingEntity>>(
                valueListenable: bookingStore,
                builder: (context, _, _) {
                  final activeBookings = bookingStore.activeBookings;
                  final historyBookings = bookingStore.historyBookings;

                  return TabBarView(
                    controller: _tabController,
                    children: [
                      AppRefreshIndicator(
                        onRefresh: () => _onRefresh(context),
                        child: activeBookings.isEmpty
                            ? ScrollableRefreshEmpty(
                                child: EmptyBookingsView(
                                  icon: Icons.calendar_today_outlined,
                                  title: 'Nenhum agendamento ativo',
                                  subtitle:
                                      'Você ainda não tem horários marcados.',
                                  actionText: 'Agendar Agora',
                                  onActionPressed: () {
                                    Navigator.pushNamed(
                                      context,
                                      '/explore_barbers',
                                    );
                                  },
                                ),
                              )
                            : isDesktopWeb
                            ? SingleChildScrollView(
                                physics: const AlwaysScrollableScrollPhysics(),
                                padding: const EdgeInsets.fromLTRB(
                                  28,
                                  8,
                                  28,
                                  36,
                                ),
                                child: LayoutBuilder(
                                  builder: (context, constraints) {
                                    const spacing = 20.0;
                                    final columns =
                                        constraints.maxWidth >= 780 &&
                                            activeBookings.length > 1
                                        ? 2
                                        : 1;
                                    final cardWidth = columns == 1
                                        ? constraints.maxWidth.clamp(0.0, 680.0)
                                        : (constraints.maxWidth -
                                                spacing * (columns - 1)) /
                                            columns;
                                    return Wrap(
                                      spacing: spacing,
                                      runSpacing: spacing,
                                      children: activeBookings.map((booking) {
                                        return SizedBox(
                                          width: cardWidth,
                                          child: Container(
                                            padding: const EdgeInsets.all(20),
                                            decoration: BoxDecoration(
                                              color: palette.surface,
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                              border: Border.all(
                                                color: palette.border,
                                              ),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: palette.cardShadow,
                                                  blurRadius: 12,
                                                  offset: const Offset(0, 4),
                                                ),
                                              ],
                                            ),
                                            child: ActiveBookingTabContent(
                                              booking: booking,
                                              onCancel: () =>
                                                  _onCancel(context, booking),
                                              onReschedule: () => _onReschedule(
                                                context,
                                                booking,
                                              ),
                                            ),
                                          ),
                                        );
                                      }).toList(),
                                    );
                                  },
                                ),
                              )
                            : ListView.separated(
                                physics: const AlwaysScrollableScrollPhysics(),
                                padding: const EdgeInsets.fromLTRB(
                                  24,
                                  8,
                                  24,
                                  32,
                                ),
                                itemCount: activeBookings.length,
                                separatorBuilder: (_, _) => const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 24),
                                  child: Divider(),
                                ),
                                itemBuilder: (context, index) {
                                  final booking = activeBookings[index];
                                  return ActiveBookingTabContent(
                                    booking: booking,
                                    onCancel: () => _onCancel(context, booking),
                                    onReschedule: () =>
                                        _onReschedule(context, booking),
                                  );
                                },
                              ),
                      ),
                      AppRefreshIndicator(
                        onRefresh: () => _onRefresh(context),
                        child: historyBookings.isEmpty
                            ? const ScrollableRefreshEmpty(
                                child: EmptyBookingsView(
                                  icon: Icons.history,
                                  title: 'Nenhum histórico',
                                  subtitle:
                                      'Você não tem agendamentos passados.',
                                ),
                              )
                            : isDesktopWeb
                            ? SingleChildScrollView(
                                physics: const AlwaysScrollableScrollPhysics(),
                                padding: const EdgeInsets.fromLTRB(
                                  28,
                                  8,
                                  28,
                                  36,
                                ),
                                child: LayoutBuilder(
                                  builder: (context, constraints) {
                                    const spacing = 18.0;
                                    final columns =
                                        constraints.maxWidth >= 700 ? 2 : 1;
                                    final cardWidth =
                                        (constraints.maxWidth -
                                            spacing * (columns - 1)) /
                                        columns;
                                    return Wrap(
                                      spacing: spacing,
                                      runSpacing: spacing,
                                      children: historyBookings
                                          .map(
                                            (booking) => SizedBox(
                                              width: cardWidth,
                                              child: _buildHistoryCard(
                                                context,
                                                booking,
                                              ),
                                            ),
                                          )
                                          .toList(),
                                    );
                                  },
                                ),
                              )
                            : ListView.separated(
                                physics: const AlwaysScrollableScrollPhysics(),
                                padding: const EdgeInsets.fromLTRB(
                                  24,
                                  8,
                                  24,
                                  32,
                                ),
                                itemCount: historyBookings.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: 16),
                                itemBuilder: (context, index) {
                                  return _buildHistoryCard(
                                    context,
                                    historyBookings[index],
                                  );
                                },
                              ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryCard(BuildContext context, BookingEntity booking) {
    final palette = context.palette;
    final date = booking.selectedDate;
    final formattedDate = date != null
        ? '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}'
        : '--/--/----';
    final isCancelled = booking.status == BookingStatus.cancelled;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  booking.barberShop.name,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: palette.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: isCancelled
                      ? Colors.red.withValues(alpha: 0.14)
                      : AppColors.success.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  booking.status.label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isCancelled ? Colors.red.shade400 : AppColors.success,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            booking.servicesSummary,
            style: TextStyle(color: palette.textSecondary, fontSize: 14),
          ),
          const SizedBox(height: 4),
          Text(
            '$formattedDate às ${booking.selectedTime ?? '--:--'} • R\$ ${booking.totalPrice.toStringAsFixed(2)}',
            style: TextStyle(color: palette.textMuted, fontSize: 13),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: OutlinedButton.icon(
              onPressed: () => _onBookAgain(context, booking),
              icon: const Icon(Icons.replay, size: 18),
              label: const Text(
                'Agendar novamente',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: palette.brandPurple,
                side: BorderSide(color: palette.brandPurple),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
