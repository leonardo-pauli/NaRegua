import 'package:barber_flow/core/presentation/cubit/navigation_cubit.dart';
import 'package:barber_flow/core/presentation/widgets/app_animations.dart';
import 'package:barber_flow/core/presentation/widgets/app_refresh_indicator.dart';
import 'package:barber_flow/core/routes/app_router.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/features/barber/domain/entities/barber_profile_entity.dart';
import 'package:barber_flow/features/barber/domain/entities/financial_summary_entity.dart';
import 'package:barber_flow/features/barber/domain/entities/working_hours_entity.dart';
import 'package:barber_flow/features/barber/domain/utils/shop_share_helper.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_agenda_bloc.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_agenda_event.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_agenda_state.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_shop_bloc.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_shop_event.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_shop_state.dart';
import 'package:barber_flow/features/barber/presentation/widgets/appointment_card.dart';
import 'package:barber_flow/features/barber/presentation/widgets/reschedule_appointment_sheet.dart';
import 'package:barber_flow/features/barber/presentation/widgets/shop_status_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class BarberDashboardPage extends StatelessWidget {
  final BarberProfileEntity profile;

  const BarberDashboardPage({super.key, required this.profile});

  Future<void> _onRefresh(
    BuildContext context,
    BarberProfileEntity currentProfile,
  ) async {
    await Future.wait([
      context.read<BarberShopBloc>().refresh(currentProfile.ownerId),
      context.read<BarberAgendaBloc>().refresh(barberShopId: currentProfile.id),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BarberShopBloc, BarberShopState>(
      builder: (context, shopState) {
        final isToggling = shopState is BarberShopLoaded
            ? (shopState.isTogglingStatus || shopState.isSaving)
            : false;
        final currentProfile =
            shopState is BarberShopLoaded ? shopState.profile : profile;
        final now = DateTime.now();
        final effectiveOpen = currentProfile.isCurrentlyOpen(now);
        final hasManualOverride = currentProfile.hasActiveManualOverride(now);
        final withinSchedule = currentProfile.isWithinWorkingHours(now);
        final statusSubtitle = hasManualOverride
            ? (effectiveOpen
                  ? 'Aberta manualmente fora do horário hoje'
                  : 'Fechada manualmente hoje')
            : (withinSchedule
                  ? 'Aberta automaticamente pelo horário (${currentProfile.todayHoursLabel})'
                  : 'Fechada (fora do horário) • Ative para abrir agora');

        final palette = context.palette;

        return Scaffold(
          backgroundColor: palette.scaffold,
          body: AppRefreshIndicator(
            onRefresh: () => _onRefresh(context, currentProfile),
            edgeOffset: MediaQuery.of(context).padding.top,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
              SliverToBoxAdapter(
                child: Container(
                  padding: EdgeInsets.fromLTRB(
                    24,
                    MediaQuery.of(context).padding.top + 20,
                    24,
                    28,
                  ),
                  decoration: const BoxDecoration(
                    gradient: AppColors.purpleHeaderGradient,
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(28),
                      bottomRight: Radius.circular(28),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppColors.primaryOrange.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.content_cut_rounded,
                          color: AppColors.primaryOrange,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Painel do Barbeiro',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              currentProfile.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          ShopShareHelper.showShareSheet(
                            context,
                            profile: currentProfile,
                          );
                        },
                        icon: const Icon(
                          Icons.share_outlined,
                          color: AppColors.white,
                        ),
                        tooltip: 'Compartilhar barbearia',
                      ),
                      IconButton(
                        onPressed: () {
                          Navigator.pushNamed(
                            context,
                            AppRouter.barberClients,
                            arguments: context.read<BarberAgendaBloc>(),
                          );
                        },
                        icon: const Icon(
                          Icons.people_outline_rounded,
                          color: AppColors.white,
                        ),
                        tooltip: 'Meus clientes',
                      ),
                      IconButton(
                        onPressed: () {
                          Navigator.pushNamed(
                            context,
                            AppRouter.barberEditShop,
                            arguments: currentProfile,
                          );
                        },
                        icon: const Icon(
                          Icons.edit_outlined,
                          color: AppColors.white,
                        ),
                        tooltip: 'Editar barbearia',
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.all(20),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    ShopStatusCard(
                      isOpen: effectiveOpen,
                      isLoading: isToggling,
                      isManualOverride: hasManualOverride,
                      statusSubtitle: statusSubtitle,
                      onToggle: (value) {
                        final todayKey = DayWorkingHours.dateKeyFor(now);
                        final matchesSchedule = value == withinSchedule;
                        context.read<BarberShopBloc>().add(
                          SaveBarberShopEvent(
                            currentProfile.copyWith(
                              isOpen: value,
                              manualStatusOverride: matchesSchedule
                                  ? null
                                  : (value ? 'open' : 'closed'),
                              manualStatusDate: matchesSchedule
                                  ? null
                                  : todayKey,
                              clearManualOverride: matchesSchedule,
                            ),
                            successMessage: value
                                ? (withinSchedule
                                      ? 'Barbearia aberta!'
                                      : 'Barbearia aberta fora do horário!')
                                : 'Barbearia fechada manualmente hoje.',
                          ),
                        );
                      },
                      onResetToAutomatic: () {
                        context.read<BarberShopBloc>().add(
                          SaveBarberShopEvent(
                            currentProfile.copyWith(
                              isOpen: withinSchedule,
                              clearManualOverride: true,
                            ),
                            successMessage:
                                'Horário automático reativado!',
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _SummaryInfoCard(
                            icon: Icons.schedule_rounded,
                            label: 'Horário hoje',
                            value: currentProfile.todayHoursLabel,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _SummaryInfoCard(
                            icon: currentProfile.isSoloBarber
                                ? Icons.person_outline
                                : Icons.groups_outlined,
                            label: 'Modelo',
                            value: currentProfile.isSoloBarber
                                ? 'Autônomo'
                                : 'Com Equipe',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    _buildLiveMonitoringSection(context),
                  ]),
                ),
              ),
            ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLiveMonitoringSection(BuildContext context) {
    final palette = context.palette;

    return BlocBuilder<BarberAgendaBloc, BarberAgendaState>(
      builder: (context, agendaState) {
        if (agendaState is BarberAgendaError) {
          return Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: palette.border),
            ),
            child: Column(
              children: [
                Text(
                  agendaState.message,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: palette.textSecondary),
                ),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: () {
                    context.read<BarberAgendaBloc>().add(
                      WatchBarberAgendaEvent(profile.id),
                    );
                  },
                  child: const Text('Tentar novamente'),
                ),
              ],
            ),
          );
        }

        if (agendaState is! BarberAgendaLoaded) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: CircularProgressIndicator(color: AppColors.primaryOrange),
            ),
          );
        }

        final nextToday = agendaState.todayActiveAppointments.take(3).toList();
        final todayFinance = FinancialSummaryCalculator.calculate(
          agendaState.allAppointments,
          period: FinancialPeriod.today,
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FadeSlideIn(
              child: _buildRevenueHighlightCard(context, todayFinance),
            ),
            const SizedBox(height: 20),
            Text(
              'Resumo de hoje',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: palette.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _MetricTile(
                    label: 'Pendentes',
                    count: agendaState.pendingTodayCount,
                    color: Colors.orange.shade600,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _MetricTile(
                    label: 'Confirmados',
                    count: agendaState.confirmedTodayCount,
                    color: Colors.blue.shade500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _MetricTile(
                    label: 'Em atendimento',
                    count: agendaState.inProgressTodayCount,
                    color: Colors.purple.shade400,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _MetricTile(
                    label: 'Concluídos',
                    count: agendaState.completedTodayCount,
                    color: AppColors.success,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Próximos clientes de hoje',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: palette.textPrimary,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    context.read<NavigationCubit>().updateIndex(1);
                  },
                  child: Text(
                    'Ver agenda',
                    style: TextStyle(
                      color: palette.brandOrange,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (nextToday.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: palette.border),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.event_available_rounded,
                      size: 36,
                      color: AppColors.primaryOrange,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Nenhum cliente na fila de hoje',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: palette.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Novos agendamentos aparecerão aqui automaticamente em tempo real.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: palette.textSecondary,
                      ),
                    ),
                  ],
                ),
              )
            else
              ...nextToday.map(
                (appt) => AppointmentCard(
                  key: ValueKey(appt.id),
                  appointment: appt,
                  isUpdating: agendaState.updatingAppointmentId == appt.id,
                  onReschedule: () async {
                    final result = await RescheduleAppointmentSheet.show(
                      context,
                      appointment: appt,
                      profile: profile,
                      existingAppointments: agendaState.allAppointments,
                    );
                    if (result != null && context.mounted) {
                      context.read<BarberAgendaBloc>().add(
                        RescheduleAppointmentEvent(
                          appointmentId: appt.id,
                          newDate: result.newDate,
                          newTime: result.newTime,
                        ),
                      );
                    }
                  },
                  onStatusChange: (newStatus) {
                    context.read<BarberAgendaBloc>().add(
                      UpdateAppointmentStatusEvent(
                        appointmentId: appt.id,
                        newStatus: newStatus,
                      ),
                    );
                  },
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildRevenueHighlightCard(
    BuildContext context,
    FinancialSummaryEntity todayFinance,
  ) {
    return BouncyTap(
      onTap: () {
        Navigator.pushNamed(
          context,
          AppRouter.barberFinancial,
          arguments: context.read<BarberAgendaBloc>(),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          gradient: AppColors.purpleHeaderGradient,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: AppColors.darkNavy.withValues(alpha: 0.25),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.primaryOrange.withValues(alpha: 0.22),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.bar_chart_rounded,
                color: AppColors.primaryOrange,
                size: 26,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Faturamento de hoje',
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    FinancialSummaryEntity.formatCurrency(
                      todayFinance.completedRevenue,
                    ),
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Previsto: ${FinancialSummaryEntity.formatCurrency(todayFinance.projectedRevenue)}',
                    style: const TextStyle(
                      color: AppColors.orangeLight,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.white),
          ],
        ),
      ),
    );
  }
}

class _SummaryInfoCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _SummaryInfoCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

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
          Icon(icon, color: palette.brandOrange, size: 22),
          const SizedBox(height: 10),
          Text(
            label,
            style: TextStyle(fontSize: 12, color: palette.textSecondary),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: palette.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  final String label;
  final int count;
  final Color color;

  const _MetricTile({
    required this.label,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: palette.border),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(
                '$count',
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: palette.textPrimary,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
