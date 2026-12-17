import 'package:barber_flow/core/presentation/widgets/app_refresh_indicator.dart';
import 'package:barber_flow/core/presentation/widgets/na_regua_ui.dart';
import 'package:barber_flow/core/presentation/responsive/responsive_layout.dart';
import 'package:barber_flow/core/presentation/widgets/web_client_navbar.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/core/theme/app_spacing.dart';
import 'package:barber_flow/core/theme/app_theme.dart';
import 'package:barber_flow/features/barber/domain/entities/appointment_entity.dart';
import 'package:barber_flow/features/barber/domain/entities/financial_summary_entity.dart';
import 'package:barber_flow/features/barber/domain/entities/shop_team_member_entity.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_agenda_bloc.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_agenda_state.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_shop_bloc.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_shop_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class BarberFinancialPage extends StatefulWidget {
  const BarberFinancialPage({super.key});

  @override
  State<BarberFinancialPage> createState() => _BarberFinancialPageState();
}

class _BarberFinancialPageState extends State<BarberFinancialPage> {
  FinancialPeriod _selectedPeriod = FinancialPeriod.today;
  String? _selectedProfessional;

  List<ShopTeamMemberEntity> _resolveTeam(BuildContext context) {
    try {
      final shopState = context.watch<BarberShopBloc>().state;
      if (shopState is BarberShopLoaded) {
        return shopState.profile.team;
      }
    } catch (_) {
      // BarberShopBloc may not be provided in isolated widget tests.
    }
    return const [];
  }

  Future<void> _onRefresh(BuildContext context) async {
    final tasks = <Future<void>>[
      context.read<BarberAgendaBloc>().refresh(),
    ];
    try {
      final shopBloc = context.read<BarberShopBloc>();
      final shopState = shopBloc.state;
      if (shopState is BarberShopLoaded) {
        tasks.add(shopBloc.refresh(shopState.profile.ownerId));
      }
    } catch (_) {
      // BarberShopBloc may not be provided in isolated widget tests.
    }
    await Future.wait(tasks);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Scaffold(
      backgroundColor: palette.scaffold,
      appBar: ResponsiveLayout.isDesktopWeb(context)
          ? const WebDesktopPageBar(
              title: 'Painel Financeiro',
              backLabel: 'Painel',
            )
          : AppBar(
              backgroundColor: AppColors.darkNavy,
              foregroundColor: AppColors.white,
              title: const Text(
                'Painel Financeiro',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
      body: BlocBuilder<BarberAgendaBloc, BarberAgendaState>(
        builder: (context, state) {
          if (state is BarberAgendaError) {
            return AppRefreshIndicator(
              onRefresh: () => _onRefresh(context),
              child: ScrollableRefreshEmpty(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    state.message,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: palette.textPrimary),
                  ),
                ),
              ),
            );
          }

          if (state is! BarberAgendaLoaded) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primaryOrange),
            );
          }

          final team = _resolveTeam(context);
          final summary = FinancialSummaryCalculator.calculate(
            state.allAppointments,
            period: _selectedPeriod,
            team: team,
            professionalFilter: _selectedProfessional,
          );
          final showTeamCommissions =
              team.isNotEmpty && summary.professionalCommissions.isNotEmpty;
          final isDesktopWeb = ResponsiveLayout.isDesktopWeb(context);

          if (isDesktopWeb) {
            return AppRefreshIndicator(
              onRefresh: () => _onRefresh(context),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 24,
                ),
                child: WebContentContainer(
                  maxWidth: 1160,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Wrap(
                        spacing: 16,
                        runSpacing: 10,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        alignment: WrapAlignment.spaceBetween,
                        children: [
                          _buildPeriodSelector(palette),
                          if (team.isNotEmpty)
                            _buildProfessionalSelector(palette, team),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 7,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _buildHeroRevenueCard(summary),
                                const SizedBox(height: 18),
                                _buildKpiRow(palette, summary),
                                const SizedBox(height: 18),
                                _buildSevenDayChart(
                                  palette,
                                  summary.lastSevenDays,
                                ),
                                if (showTeamCommissions) ...[
                                  const SizedBox(height: 18),
                                  _buildCommissionsCard(palette, summary),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(width: 22),
                          Expanded(
                            flex: 5,
                            child: Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: palette.surface,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: palette.border),
                                boxShadow: [
                                  BoxShadow(
                                    color: palette.cardShadow,
                                    blurRadius: 14,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.receipt_long_outlined,
                                        size: 20,
                                        color: palette.brandOrange,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          'Extrato de Atendimentos',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: palette.textPrimary,
                                          ),
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: palette.surfaceElevated,
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        child: Text(
                                          '${summary.completedAppointments.length}',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                            color: palette.textSecondary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 14),
                                  if (summary.completedAppointments.isEmpty)
                                    _buildEmptyStatement(palette)
                                  else
                                    ...summary.completedAppointments.map(
                                      (appt) => _StatementTile(
                                        key: ValueKey(appt.id),
                                        appointment: appt,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            );
          }

          return AppRefreshIndicator(
            onRefresh: () => _onRefresh(context),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(20),
              children: [
                _buildPeriodSelector(palette),
                if (team.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  _buildProfessionalSelector(palette, team),
                ],
                const SizedBox(height: 16),
                _buildHeroRevenueCard(summary),
                const SizedBox(height: 16),
                _buildKpiRow(palette, summary),
                const SizedBox(height: 20),
                _buildSevenDayChart(palette, summary.lastSevenDays),
                if (showTeamCommissions) ...[
                  const SizedBox(height: 20),
                  _buildCommissionsCard(palette, summary),
                ],
                const SizedBox(height: 20),
                Text(
                  'Extrato de Atendimentos Concluídos',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                if (summary.completedAppointments.isEmpty)
                  _buildEmptyStatement(palette)
                else
                  ...summary.completedAppointments.map(
                    (appt) => _StatementTile(
                      key: ValueKey(appt.id),
                      appointment: appt,
                    ),
                  ),
                const SizedBox(height: 16),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPeriodSelector(AppPalette palette) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: FinancialPeriod.values.map((period) {
          final selected = _selectedPeriod == period;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(period.label),
              selected: selected,
              selectedColor: AppColors.primaryOrange,
              labelStyle: TextStyle(
                color: selected ? AppColors.white : palette.textPrimary,
                fontWeight: FontWeight.w600,
              ),
              backgroundColor: palette.surface,
              onSelected: (_) => setState(() => _selectedPeriod = period),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildProfessionalSelector(
    AppPalette palette,
    List<ShopTeamMemberEntity> team,
  ) {
    final names = team
        .map((m) => m.name.trim())
        .where((n) => n.isNotEmpty)
        .toSet()
        .toList();
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: const Text('Todos'),
              selected: _selectedProfessional == null,
              selectedColor: AppColors.primaryOrange,
              labelStyle: TextStyle(
                color: _selectedProfessional == null
                    ? AppColors.white
                    : palette.textPrimary,
                fontWeight: FontWeight.w600,
              ),
              backgroundColor: palette.surface,
              onSelected: (_) => setState(() => _selectedProfessional = null),
            ),
          ),
          ...names.map((name) {
            final selected = _selectedProfessional == name;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(name),
                selected: selected,
                selectedColor: AppColors.primaryOrange,
                labelStyle: TextStyle(
                  color: selected ? AppColors.white : palette.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
                backgroundColor: palette.surface,
                onSelected: (_) =>
                    setState(() => _selectedProfessional = name),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildCommissionsCard(
    AppPalette palette,
    FinancialSummaryEntity summary,
  ) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.groups_outlined,
                color: AppColors.primaryOrange,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Comissões por Profissional',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: palette.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.primaryOrange.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total de repasses',
                        style: TextStyle(
                          fontSize: 11,
                          color: palette.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        FinancialSummaryEntity.formatCurrency(
                          summary.totalCommissionPayout,
                        ),
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: palette.brandOrange,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.success.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Líquido da barbearia',
                        style: TextStyle(
                          fontSize: 11,
                          color: palette.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        FinancialSummaryEntity.formatCurrency(
                          summary.shopNetRevenue,
                        ),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppColors.success,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...summary.professionalCommissions.map((item) {
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: palette.surfaceElevated,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                item.professionalName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  color: palette.textPrimary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: palette.brandPurple.withValues(
                                  alpha: 0.16,
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                item.formattedPercent,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: palette.brandPurple,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${item.completedCount} ${item.completedCount == 1 ? 'atendimento' : 'atendimentos'} • Bruto: ${FinancialSummaryEntity.formatCurrency(item.grossRevenue)}',
                          style: TextStyle(
                            fontSize: 12,
                            color: palette.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        FinancialSummaryEntity.formatCurrency(
                          item.commissionAmount,
                        ),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: palette.brandOrange,
                        ),
                      ),
                      Text(
                        'Casa: ${FinancialSummaryEntity.formatCurrency(item.shopNetAmount)}',
                        style: TextStyle(
                          fontSize: 11,
                          color: palette.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildHeroRevenueCard(FinancialSummaryEntity summary) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.darkNavy,
        borderRadius: AppRadius.card,
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(height: 3, color: AppColors.primaryOrange),
          Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'FATURAMENTO REALIZADO (${summary.period.label.toUpperCase()})',
                  style: const TextStyle(
                    color: Colors.white60,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.1,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  FinancialSummaryEntity.formatCurrency(
                    summary.completedRevenue,
                  ),
                  style: AppTheme.displayStyle(
                    color: AppColors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: _HeroSubMetric(
                        label: 'Previsto (ativos)',
                        value: FinancialSummaryEntity.formatCurrency(
                          summary.projectedRevenue,
                        ),
                        valueColor: AppColors.orangeLight,
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 32,
                      color: Colors.white24,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _HeroSubMetric(
                        label: 'Ticket Médio',
                        value: FinancialSummaryEntity.formatCurrency(
                          summary.averageTicket,
                        ),
                        valueColor: AppColors.white,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKpiRow(AppPalette palette, FinancialSummaryEntity summary) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: AppRadius.card,
        border: Border.all(color: palette.border),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Expanded(
              child: NaReguaMetricCell(
                label: 'Concluídos',
                value: '${summary.completedCount}',
                valueColor: AppColors.success,
              ),
            ),
            VerticalDivider(width: 20, color: palette.divider),
            Expanded(
              child: NaReguaMetricCell(
                label: 'Cancelados',
                value: '${summary.cancelledCount}',
                valueColor: AppColors.error,
              ),
            ),
            VerticalDivider(width: 20, color: palette.divider),
            Expanded(
              child: NaReguaMetricCell(
                label: 'Conclusão',
                value: '${summary.completionRate.toStringAsFixed(0)}%',
                valueColor: palette.brandOrange,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSevenDayChart(
    AppPalette palette,
    List<DailyRevenuePoint> points,
  ) {
    final maxAmount = points.fold<double>(
      0.0,
      (maxVal, p) => p.amount > maxVal ? p.amount : maxVal,
    );

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Faturamento nos últimos 7 dias',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: palette.textPrimary,
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 120,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: points.map((point) {
                final ratio = maxAmount > 0 ? (point.amount / maxAmount) : 0.0;
                final barHeight = (ratio * 76).clamp(6.0, 76.0);

                return Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        point.amount > 0
                            ? point.amount.toStringAsFixed(0)
                            : '-',
                        style: TextStyle(
                          fontSize: 10,
                          color: palette.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        width: 20,
                        height: barHeight,
                        decoration: BoxDecoration(
                          color: point.amount > 0
                              ? AppColors.primaryOrange
                              : palette.surfaceElevated,
                          borderRadius: AppRadius.tag,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        point.label,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: palette.textPrimary,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyStatement(AppPalette palette) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        children: [
          Icon(
            Icons.receipt_long_outlined,
            size: 40,
            color: palette.textMuted,
          ),
          const SizedBox(height: 8),
          Text(
            'Nenhum atendimento concluído neste período',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: palette.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroSubMetric extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;

  const _HeroSubMetric({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white60, fontSize: 12),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            color: valueColor,
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class _StatementTile extends StatelessWidget {
  final AppointmentEntity appointment;

  const _StatementTile({super.key, required this.appointment});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: palette.border),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.success.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.check_circle_outline,
              color: AppColors.success,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  appointment.clientName,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: palette.textPrimary,
                    fontSize: 14,
                  ),
                ),
                Text(
                  '${appointment.servicesSummary} • ${appointment.formattedDate} ${appointment.scheduledTime}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: palette.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            appointment.formattedPrice,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.success,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}
