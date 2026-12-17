import 'package:barber_flow/core/presentation/responsive/responsive_layout.dart';
import 'package:barber_flow/core/presentation/widgets/app_animations.dart';
import 'package:barber_flow/core/presentation/widgets/app_refresh_indicator.dart';
import 'package:barber_flow/core/presentation/widgets/app_toast.dart';
import 'package:barber_flow/core/presentation/widgets/creative_ui_widgets.dart';
import 'package:barber_flow/core/presentation/widgets/custom_button.dart';
import 'package:barber_flow/core/routes/app_router.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/core/theme/app_spacing.dart';
import 'package:barber_flow/core/theme/app_theme.dart';
import 'package:barber_flow/features/barber/domain/entities/appointment_entity.dart';
import 'package:barber_flow/features/barber/domain/entities/barber_profile_entity.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_agenda_bloc.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_agenda_event.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_agenda_state.dart';
import 'package:barber_flow/features/barber/presentation/widgets/appointment_card.dart';
import 'package:barber_flow/features/barber/presentation/widgets/manual_appointment_sheet.dart';
import 'package:barber_flow/features/barber/presentation/widgets/reschedule_appointment_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class BarberAgendaPage extends StatefulWidget {
  final String barberShopId;
  final BarberProfileEntity? profile;

  const BarberAgendaPage({
    super.key,
    required this.barberShopId,
    this.profile,
  });

  @override
  State<BarberAgendaPage> createState() => _BarberAgendaPageState();
}

class _BarberAgendaPageState extends State<BarberAgendaPage> {
  bool _showHistory = false;

  Future<void> _onRefresh(BuildContext context) {
    return context.read<BarberAgendaBloc>().refresh(
      barberShopId: widget.barberShopId,
    );
  }

  Future<void> _openManualAppointmentSheet(BuildContext context) async {
    final agendaState = context.read<BarberAgendaBloc>().state;
    final existing = agendaState is BarberAgendaLoaded
        ? agendaState.allAppointments
        : const <AppointmentEntity>[];

    final appointment = await ManualAppointmentSheet.show(
      context,
      barberShopId: widget.barberShopId,
      profile: widget.profile,
      existingAppointments: existing,
    );
    if (appointment != null && context.mounted) {
      context.read<BarberAgendaBloc>().add(
        CreateManualAppointmentEvent(appointment),
      );
    }
  }

  Future<void> _openRescheduleSheet(
    BuildContext context,
    AppointmentEntity appointment,
    List<AppointmentEntity> allAppointments,
  ) async {
    final result = await RescheduleAppointmentSheet.show(
      context,
      appointment: appointment,
      profile: widget.profile,
      existingAppointments: allAppointments,
    );
    if (result != null && context.mounted) {
      context.read<BarberAgendaBloc>().add(
        RescheduleAppointmentEvent(
          appointmentId: appointment.id,
          newDate: result.newDate,
          newTime: result.newTime,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDesktop = ResponsiveLayout.isDesktopWeb(context);

    return Scaffold(
      backgroundColor: palette.scaffold,
      floatingActionButton: isDesktop
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _openManualAppointmentSheet(context),
              backgroundColor: AppColors.primaryOrange,
              foregroundColor: AppColors.white,
              elevation: 0,
              shape: const RoundedRectangleBorder(
                borderRadius: AppRadius.control,
              ),
              icon: const Icon(Icons.add_rounded),
              label: const Text(
                'Novo encaixe',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
      appBar: isDesktop
          ? null
          : AppBar(
              backgroundColor: AppColors.darkNavy,
              foregroundColor: AppColors.white,
              automaticallyImplyLeading: false,
              title: const Text(
                'Agenda de Clientes',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              actions: [
                IconButton(
                  onPressed: () {
                    Navigator.pushNamed(
                      context,
                      AppRouter.barberManageTimeBlocks,
                    );
                  },
                  icon: const Icon(Icons.event_busy_outlined),
                  tooltip: 'Folgas e bloqueios',
                ),
              ],
            ),
      body: BlocConsumer<BarberAgendaBloc, BarberAgendaState>(
        listener: (context, state) {
          if (state is BarberAgendaLoaded) {
            if (state.actionError != null) {
              AppToast.error(context, state.actionError!);
            } else if (state.actionSuccessMessage != null) {
              AppToast.success(context, state.actionSuccessMessage!);
            }
          }
        },
        builder: (context, state) {
          if (state is BarberAgendaError) {
            return AppRefreshIndicator(
              onRefresh: () => _onRefresh(context),
              child: ScrollableRefreshEmpty(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        size: 52,
                        color: AppColors.primaryOrange,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        state.message,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 15,
                          color: palette.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 20),
                      CustomButton(
                        text: 'Tentar novamente',
                        onPressed: () {
                          context.read<BarberAgendaBloc>().add(
                            WatchBarberAgendaEvent(widget.barberShopId),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            );
          }

          if (state is! BarberAgendaLoaded) {
            return ListView(
              padding: const EdgeInsets.all(20),
              children: const [
                AppShimmerCard(height: 112),
                SizedBox(height: 14),
                AppShimmerCard(height: 112),
                SizedBox(height: 14),
                AppShimmerCard(height: 112),
              ],
            );
          }

          final items = _showHistory
              ? state.historyAppointments
              : state.activeAppointments;

          if (isDesktop) {
            return WebContentContainer(
              maxWidth: 1160,
              desktopPadding: const EdgeInsets.fromLTRB(32, 28, 32, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Agenda de Clientes',
                              style: AppTheme.displayStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w700,
                                color: palette.textPrimary,
                                letterSpacing: -0.6,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Gerencie atendimentos, reagendamentos e encaixes em tempo real.',
                              style: TextStyle(
                                fontSize: 13.5,
                                color: palette.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: () {
                          Navigator.pushNamed(
                            context,
                            AppRouter.barberManageTimeBlocks,
                          );
                        },
                        icon: const Icon(Icons.event_busy_outlined, size: 17),
                        label: const Text(
                          'Folgas',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: palette.textPrimary,
                          side: BorderSide(color: palette.border),
                          minimumSize: const Size(0, 44),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton.icon(
                        onPressed: () => _openManualAppointmentSheet(context),
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text(
                          'Novo encaixe',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryOrange,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          minimumSize: const Size(0, 44),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  // Compact single-row filter bar
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: palette.surface,
                      borderRadius: AppRadius.card,
                      border: Border.all(color: palette.border),
                    ),
                    child: Row(
                      children: [
                        ...AgendaDateFilter.values.map((filter) {
                          final selected = state.dateFilter == filter;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(filter.label),
                              selected: selected,
                              selectedColor: AppColors.primaryOrange,
                              labelStyle: TextStyle(
                                color: selected
                                    ? AppColors.white
                                    : palette.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                              backgroundColor: palette.surfaceElevated,
                              onSelected: (_) {
                                context.read<BarberAgendaBloc>().add(
                                  ChangeAgendaDateFilterEvent(filter),
                                );
                              },
                            ),
                          );
                        }),
                        const Spacer(),
                        SizedBox(
                          width: 280,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: palette.surfaceElevated,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: _SegmentTab(
                                    label:
                                        'Ativos (${state.activeAppointments.length})',
                                    selected: !_showHistory,
                                    onTap: () =>
                                        setState(() => _showHistory = false),
                                  ),
                                ),
                                Expanded(
                                  child: _SegmentTab(
                                    label:
                                        'Histórico (${state.historyAppointments.length})',
                                    selected: _showHistory,
                                    onTap: () =>
                                        setState(() => _showHistory = true),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: items.isEmpty
                        ? _buildEmptyState(state.dateFilter)
                        : _buildDesktopGrid(
                            context,
                            items,
                            state.allAppointments,
                            state.updatingAppointmentId,
                          ),
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              Container(
                color: palette.surface,
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
                child: Column(
                  children: [
                    Row(
                      children: AgendaDateFilter.values.map((filter) {
                        final selected = state.dateFilter == filter;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(filter.label),
                            selected: selected,
                            selectedColor: AppColors.primaryOrange,
                            labelStyle: TextStyle(
                              color: selected
                                  ? AppColors.white
                                  : palette.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                            backgroundColor: palette.surfaceElevated,
                            onSelected: (_) {
                              context.read<BarberAgendaBloc>().add(
                                ChangeAgendaDateFilterEvent(filter),
                              );
                            },
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: palette.border),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _SegmentTab(
                              label: 'Ativos (${state.activeAppointments.length})',
                              selected: !_showHistory,
                              onTap: () => setState(() => _showHistory = false),
                            ),
                          ),
                          Expanded(
                            child: _SegmentTab(
                              label:
                                  'Histórico (${state.historyAppointments.length})',
                              selected: _showHistory,
                              onTap: () => setState(() => _showHistory = true),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: AppRefreshIndicator(
                  onRefresh: () => _onRefresh(context),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    child: KeyedSubtree(
                      key: ValueKey('${state.dateFilter.name}-$_showHistory'),
                      child: items.isEmpty
                          ? ScrollableRefreshEmpty(
                              child: _buildEmptyState(state.dateFilter),
                            )
                          : _buildList(
                              context,
                              items,
                              state.allAppointments,
                              state.updatingAppointmentId,
                            ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildDesktopGrid(
    BuildContext context,
    List<AppointmentEntity> items,
    List<AppointmentEntity> allAppointments,
    String? updatingId,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final colWidth = (constraints.maxWidth - 20) / 2;
        return SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 32),
          child: Wrap(
            spacing: 20,
            runSpacing: 4,
            children: items.map((item) {
              return SizedBox(
                width: colWidth.clamp(320, 560),
                child: AppointmentCard(
                  key: ValueKey(item.id),
                  appointment: item,
                  isUpdating: updatingId == item.id,
                  onReschedule: () =>
                      _openRescheduleSheet(context, item, allAppointments),
                  onStatusChange: (newStatus) {
                    context.read<BarberAgendaBloc>().add(
                      UpdateAppointmentStatusEvent(
                        appointmentId: item.id,
                        newStatus: newStatus,
                      ),
                    );
                  },
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }

  Widget _buildList(
    BuildContext context,
    List<AppointmentEntity> items,
    List<AppointmentEntity> allAppointments,
    String? updatingId,
  ) {
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 88),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return FadeSlideIn(
          delay: Duration(milliseconds: (index.clamp(0, 5)) * 35),
          child: AppointmentCard(
            key: ValueKey(item.id),
            appointment: item,
            isUpdating: updatingId == item.id,
            onReschedule: () =>
                _openRescheduleSheet(context, item, allAppointments),
            onStatusChange: (newStatus) {
              context.read<BarberAgendaBloc>().add(
                UpdateAppointmentStatusEvent(
                  appointmentId: item.id,
                  newStatus: newStatus,
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(AgendaDateFilter filter) {
    final palette = context.palette;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LayeredEmptyMedallion(
              icon: _showHistory
                  ? Icons.history_rounded
                  : Icons.event_available_rounded,
              size: 86,
            ),
            const SizedBox(height: 16),
            Text(
              _showHistory
                  ? 'Nenhum atendimento no histórico'
                  : 'Nenhum agendamento ativo (${filter.label.toLowerCase()})',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: palette.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Assim que um cliente agendar pelo app, ele aparecerá aqui em tempo real.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: palette.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

class _SegmentTab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SegmentTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 8),
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.displayStyle(
                color: selected ? palette.textPrimary : palette.textMuted,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                fontSize: 13.5,
                letterSpacing: -0.2,
              ),
            ),
          ),
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            height: 2.5,
            width: selected ? double.infinity : 0,
            color: AppColors.primaryOrange,
          ),
        ],
      ),
    );
  }
}
