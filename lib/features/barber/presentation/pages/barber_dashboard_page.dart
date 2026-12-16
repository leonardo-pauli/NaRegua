import 'package:barber_flow/core/presentation/cubit/navigation_cubit.dart';
import 'package:barber_flow/core/presentation/responsive/responsive_layout.dart';
import 'package:barber_flow/core/presentation/widgets/app_animations.dart';
import 'package:barber_flow/core/presentation/widgets/app_icons.dart';
import 'package:barber_flow/core/presentation/widgets/app_refresh_indicator.dart';
import 'package:barber_flow/core/routes/app_router.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/features/barber/domain/entities/appointment_entity.dart';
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

        void handleStatusToggle(bool value) {
          final todayKey = DayWorkingHours.dateKeyFor(now);
          final matchesSchedule = value == withinSchedule;
          context.read<BarberShopBloc>().add(
            SaveBarberShopEvent(
              currentProfile.copyWith(
                isOpen: value,
                manualStatusOverride: matchesSchedule
                    ? null
                    : (value ? 'open' : 'closed'),
                manualStatusDate: matchesSchedule ? null : todayKey,
                clearManualOverride: matchesSchedule,
              ),
              successMessage: value
                  ? (withinSchedule
                        ? 'Barbearia aberta!'
                        : 'Barbearia aberta fora do horário!')
                  : 'Barbearia fechada manualmente hoje.',
            ),
          );
        }

        void handleResetAutomatic() {
          context.read<BarberShopBloc>().add(
            SaveBarberShopEvent(
              currentProfile.copyWith(
                isOpen: withinSchedule,
                clearManualOverride: true,
              ),
              successMessage: 'Horário automático reativado!',
            ),
          );
        }

        if (ResponsiveLayout.isDesktopWeb(context)) {
          return Scaffold(
            backgroundColor: palette.scaffold,
            body: SingleChildScrollView(
              child: WebContentContainer(
                desktopPadding: const EdgeInsets.fromLTRB(32, 28, 32, 48),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // SaaS Top Greeting Bar
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Painel de Gestão',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: palette.brandOrange,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                currentProfile.name,
                                style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w800,
                                  color: palette.textPrimary,
                                  letterSpacing: -0.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: () {
                            Navigator.pushNamed(
                              context,
                              AppRouter.barberEditShop,
                              arguments: currentProfile,
                            );
                          },
                          icon: const Icon(Icons.edit_outlined, size: 17),
                          label: const Text(
                            'Editar Barbearia',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: palette.textPrimary,
                            side: BorderSide(color: palette.border),
                            minimumSize: const Size(0, 44),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 13,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        ElevatedButton.icon(
                          onPressed: () {
                            ShopShareHelper.showShareSheet(
                              context,
                              profile: currentProfile,
                            );
                          },
                          icon: const Icon(Icons.share_rounded, size: 17),
                          label: const Text(
                            'Divulgar Link',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryOrange,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            minimumSize: const Size(0, 44),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 13,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),
                    // 2-Column SaaS Cockpit
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 7,
                          child: _buildLiveMonitoringSection(context),
                        ),
                        const SizedBox(width: 24),
                        Expanded(
                          flex: 4,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              ShopStatusCard(
                                isOpen: effectiveOpen,
                                isLoading: isToggling,
                                isManualOverride: hasManualOverride,
                                statusSubtitle: statusSubtitle,
                                onToggle: handleStatusToggle,
                                onResetToAutomatic: handleResetAutomatic,
                              ),
                              const SizedBox(height: 16),
                              _DesktopInfoTile(
                                icon: Icons.schedule_rounded,
                                label: 'Horário hoje',
                                value: currentProfile.todayHoursLabel,
                              ),
                              const SizedBox(height: 12),
                              _DesktopInfoTile(
                                icon: currentProfile.isSoloBarber
                                    ? Icons.person_outline
                                    : Icons.groups_outlined,
                                label: 'Modelo de atendimento',
                                value: currentProfile.isSoloBarber
                                    ? 'Barbeiro Autônomo'
                                    : 'Barbearia com Equipe',
                              ),
                              const SizedBox(height: 12),
                              _DesktopInfoTile(
                                icon: Icons.star_rounded,
                                label: 'Avaliação da Barbearia',
                                value: currentProfile.reviewsCount > 0
                                    ? '${currentProfile.rating.toStringAsFixed(1)} ★ (${currentProfile.reviewsCount})'
                                    : 'Sem avaliações ainda',
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        }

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
                        child: Center(
                          child: AppIcons.scissorsComb(
                            size: 24,
                            color: AppColors.primaryOrange,
                          ),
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
          return const Column(
            children: [
              AppShimmerCard(height: 112),
              SizedBox(height: 14),
              AppShimmerCard(height: 136),
            ],
          );
        }

        final nextInChair = agendaState.nextInChairAppointment;
        final overduePending = agendaState.overduePendingAppointments;
        final nextToday = agendaState.todayActiveAppointments.take(3).toList();
        final todayFinance = FinancialSummaryCalculator.calculate(
          agendaState.allAppointments,
          period: FinancialPeriod.today,
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (overduePending.isNotEmpty) ...[
              FadeSlideIn(
                child: _OverduePendingAlertBanner(
                  count: overduePending.length,
                  onTap: () => context.read<NavigationCubit>().updateIndex(1),
                ),
              ),
              const SizedBox(height: 14),
            ],
            if (nextInChair != null) ...[
              FadeSlideIn(
                child: _NextInChairCard(
                  appointment: nextInChair,
                  onTap: () => context.read<NavigationCubit>().updateIndex(1),
                ),
              ),
              const SizedBox(height: 16),
            ],
            FadeSlideIn(
              delay: const Duration(milliseconds: 50),
              child: _buildRevenueHighlightCard(context, todayFinance),
            ),
            const SizedBox(height: 16),
            FadeSlideIn(
              delay: const Duration(milliseconds: 90),
              child: _WeeklyRevenueBarChart(
                appointments: agendaState.allAppointments,
              ),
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
                Expanded(
                  child: Text(
                    'Próximos clientes de hoje',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: palette.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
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
                fontSize: 12.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OverduePendingAlertBanner extends StatelessWidget {
  final int count;
  final VoidCallback onTap;

  const _OverduePendingAlertBanner({
    required this.count,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final bg = isDark
        ? Colors.red.shade900.withValues(alpha: 0.35)
        : Colors.red.shade50;
    final border = isDark
        ? Colors.red.shade400.withValues(alpha: 0.45)
        : Colors.red.shade200;
    final fg = isDark ? Colors.red.shade200 : Colors.red.shade800;

    return BouncyTap(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: border),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.16),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.notification_important_rounded,
                color: fg,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    count == 1
                        ? '1 agendamento passou sem confirmação'
                        : '$count agendamentos passaram sem confirmação',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: fg,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Toque para revisar, confirmar ou cancelar na agenda.',
                    style: TextStyle(
                      fontSize: 12,
                      color: fg.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: fg),
          ],
        ),
      ),
    );
  }
}

class _NextInChairCard extends StatelessWidget {
  final AppointmentEntity appointment;
  final VoidCallback onTap;

  const _NextInChairCard({
    required this.appointment,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return BouncyTap(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: AppColors.orangeAccentGradient,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryOrange.withValues(alpha: 0.28),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.schedule_rounded,
                    color: Colors.white,
                    size: 16,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    appointment.scheduledTime,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text(
                      'PRÓXIMO DA CADEIRA',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    appointment.clientName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    appointment.servicesSummary.isEmpty
                        ? 'Serviço agendado'
                        : appointment.servicesSummary,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.88),
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: Colors.white,
              size: 24,
            ),
          ],
        ),
      ),
    );
  }
}

class _WeeklyRevenueBarChart extends StatelessWidget {
  final List<AppointmentEntity> appointments;

  const _WeeklyRevenueBarChart({required this.appointments});

  static const _dayLabels = ['Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb', 'Dom'];

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final days = List.generate(7, (i) => today.subtract(Duration(days: 6 - i)));
    final totals = List<double>.filled(7, 0);

    for (final apt in appointments) {
      if (apt.status.name == 'cancelled' || apt.status.name == 'noShow') {
        continue;
      }
      final d = DateTime(
        apt.scheduledDate.year,
        apt.scheduledDate.month,
        apt.scheduledDate.day,
      );
      final diff = today.difference(d).inDays;
      if (diff >= 0 && diff < 7) {
        totals[6 - diff] += apt.totalPrice;
      }
    }

    final maxVal = totals.fold<double>(0, (m, v) => v > m ? v : m);
    final weekSum = totals.fold<double>(0, (s, v) => s + v);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Últimos 7 dias',
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: palette.textPrimary,
                ),
              ),
              Text(
                'R\$ ${weekSum.toStringAsFixed(0)}',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: palette.brandOrange,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 86,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(7, (i) {
                final val = totals[i];
                final isToday = i == 6;
                final ratio = maxVal > 0 ? (val / maxVal).clamp(0.08, 1.0) : 0.08;
                final barHeight = 56 * ratio;
                final weekdayIndex = (days[i].weekday - 1).clamp(0, 6);

                return Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 360),
                        curve: Curves.easeOutCubic,
                        width: 22,
                        height: barHeight,
                        decoration: BoxDecoration(
                          gradient: isToday
                              ? AppColors.orangeAccentGradient
                              : AppColors.purpleHeaderGradient,
                          borderRadius: BorderRadius.circular(7),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _dayLabels[weekdayIndex],
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight:
                              isToday ? FontWeight.w800 : FontWeight.w500,
                          color: isToday
                              ? palette.brandOrange
                              : palette.textSecondary,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}


class _DesktopInfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DesktopInfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: palette.border),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: palette.brandOrange.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 20, color: palette.brandOrange),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: palette.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: palette.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
