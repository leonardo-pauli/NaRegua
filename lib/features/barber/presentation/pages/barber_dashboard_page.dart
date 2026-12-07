import 'package:barber_flow/core/routes/app_router.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/features/barber/domain/entities/barber_profile_entity.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_shop_bloc.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_shop_event.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_shop_state.dart';
import 'package:barber_flow/features/barber/presentation/widgets/shop_status_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class BarberDashboardPage extends StatelessWidget {
  final BarberProfileEntity profile;

  const BarberDashboardPage({super.key, required this.profile});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BarberShopBloc, BarberShopState>(
      builder: (context, state) {
        final isToggling =
            state is BarberShopLoaded ? state.isTogglingStatus : false;
        final currentProfile =
            state is BarberShopLoaded ? state.profile : profile;

        return Scaffold(
          backgroundColor: const Color(0xFFF8F9FB),
          body: CustomScrollView(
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
                    color: AppColors.darkNavy,
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(28),
                      bottomRight: Radius.circular(28),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: AppColors.primaryOrange.withValues(
                                alpha: 0.2,
                              ),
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
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.all(20),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    ShopStatusCard(
                      isOpen: currentProfile.isOpen,
                      isLoading: isToggling,
                      onToggle: (value) {
                        context.read<BarberShopBloc>().add(
                          ToggleShopOpenStatusEvent(
                            ownerId: currentProfile.ownerId,
                            isOpen: value,
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 16),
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
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: AppColors.darkNavy.withValues(
                                    alpha: 0.08,
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.calendar_month_rounded,
                                  color: AppColors.darkNavy,
                                ),
                              ),
                              const SizedBox(width: 12),
                              const Expanded(
                                child: Text(
                                  'Agenda e Monitoramento de Clientes',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.darkNavy,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Sua barbearia já está configurada no Firestore. '
                            'Na próxima etapa, os agendamentos e a fila de clientes '
                            'aparecerão aqui em tempo real para confirmar, iniciar e concluir atendimentos.',
                            style: TextStyle(
                              fontSize: 14,
                              height: 1.45,
                              color: AppColors.textGray,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ]),
                ),
              ),
            ],
          ),
        );
      },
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
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.primaryOrange, size: 22),
          const SizedBox(height: 10),
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: AppColors.textGray),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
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
