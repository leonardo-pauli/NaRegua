import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/features/barber/domain/entities/appointment_entity.dart';
import 'package:barber_flow/features/barber/domain/entities/financial_summary_entity.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_agenda_bloc.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_agenda_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class BarberFinancialPage extends StatefulWidget {
  const BarberFinancialPage({super.key});

  @override
  State<BarberFinancialPage> createState() => _BarberFinancialPageState();
}

class _BarberFinancialPageState extends State<BarberFinancialPage> {
  FinancialPeriod _selectedPeriod = FinancialPeriod.today;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      appBar: AppBar(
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
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  state.message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.darkNavy),
                ),
              ),
            );
          }

          if (state is! BarberAgendaLoaded) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primaryOrange),
            );
          }

          final summary = FinancialSummaryCalculator.calculate(
            state.allAppointments,
            period: _selectedPeriod,
          );

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _buildPeriodSelector(),
              const SizedBox(height: 16),
              _buildHeroRevenueCard(summary),
              const SizedBox(height: 16),
              _buildKpiRow(summary),
              const SizedBox(height: 20),
              _buildSevenDayChart(summary.lastSevenDays),
              const SizedBox(height: 20),
              _buildPaymentBreakdownCard(summary),
              const SizedBox(height: 20),
              const Text(
                'Extrato de Atendimentos Concluídos',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkNavy,
                ),
              ),
              const SizedBox(height: 12),
              if (summary.completedAppointments.isEmpty)
                _buildEmptyStatement()
              else
                ...summary.completedAppointments.map(
                  (appt) => _StatementTile(
                    key: ValueKey(appt.id),
                    appointment: appt,
                  ),
                ),
              const SizedBox(height: 16),
            ],
          );
        },
      ),
    );
  }

  Widget _buildPeriodSelector() {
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
              selectedColor: AppColors.darkNavy,
              labelStyle: TextStyle(
                color: selected ? AppColors.white : AppColors.textDark,
                fontWeight: FontWeight.w600,
              ),
              backgroundColor: AppColors.white,
              onSelected: (_) => setState(() => _selectedPeriod = period),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildHeroRevenueCard(FinancialSummaryEntity summary) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.darkNavy,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Faturamento Realizado (${summary.period.label})',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            FinancialSummaryEntity.formatCurrency(summary.completedRevenue),
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 30,
              fontWeight: FontWeight.bold,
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
                  valueColor: AppColors.primaryOrange,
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
    );
  }

  Widget _buildKpiRow(FinancialSummaryEntity summary) {
    return Row(
      children: [
        Expanded(
          child: _SmallKpiCard(
            label: 'Concluídos',
            value: '${summary.completedCount}',
            color: Colors.green.shade700,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _SmallKpiCard(
            label: 'Cancelados',
            value: '${summary.cancelledCount}',
            color: Colors.red.shade700,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _SmallKpiCard(
            label: 'Conclusão',
            value: '${summary.completionRate.toStringAsFixed(0)}%',
            color: AppColors.darkNavy,
          ),
        ),
      ],
    );
  }

  Widget _buildSevenDayChart(List<DailyRevenuePoint> points) {
    final maxAmount = points.fold<double>(
      0.0,
      (maxVal, p) => p.amount > maxVal ? p.amount : maxVal,
    );

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Faturamento nos últimos 7 dias',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: AppColors.darkNavy,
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
                        style: const TextStyle(
                          fontSize: 10,
                          color: AppColors.textGray,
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
                              : AppColors.inputFill,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        point.label,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.darkNavy,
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

  Widget _buildPaymentBreakdownCard(FinancialSummaryEntity summary) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Por forma de pagamento',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: AppColors.darkNavy,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _PaymentRow(
                  icon: Icons.smartphone_rounded,
                  label: 'Pelo App',
                  value: FinancialSummaryEntity.formatCurrency(
                    summary.appPaymentRevenue,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _PaymentRow(
                  icon: Icons.storefront_outlined,
                  label: 'Na Barbearia',
                  value: FinancialSummaryEntity.formatCurrency(
                    summary.inPersonPaymentRevenue,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyStatement() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.receipt_long_outlined,
            size: 40,
            color: AppColors.textGray,
          ),
          SizedBox(height: 8),
          Text(
            'Nenhum atendimento concluído neste período',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.darkNavy,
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

class _SmallKpiCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _SmallKpiCard({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, color: AppColors.textGray),
          ),
        ],
      ),
    );
  }
}

class _PaymentRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _PaymentRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.inputFill,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.primaryOrange),
          const SizedBox(height: 6),
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: AppColors.textGray),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppColors.darkNavy,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatementTile extends StatelessWidget {
  final AppointmentEntity appointment;

  const _StatementTile({super.key, required this.appointment});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              Icons.check_circle_outline,
              color: Colors.green.shade700,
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
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkNavy,
                    fontSize: 14,
                  ),
                ),
                Text(
                  '${appointment.servicesSummary} • ${appointment.formattedDate} ${appointment.scheduledTime}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textGray,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            appointment.formattedPrice,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.green.shade700,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}
