import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Animated container that gives each onboarding slide a soft floating entrance
/// and optional real screenshot support via [assetImagePath].
class OnboardingVisualStage extends StatefulWidget {
  final Widget mockup;
  final String? assetImagePath;
  final Color accentColor;

  const OnboardingVisualStage({
    super.key,
    required this.mockup,
    this.assetImagePath,
    this.accentColor = AppColors.primaryOrange,
  });

  @override
  State<OnboardingVisualStage> createState() => _OnboardingVisualStageState();
}

class _OnboardingVisualStageState extends State<OnboardingVisualStage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _floatController;
  late final Animation<double> _floatOffset;

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);
    _floatOffset = Tween<double>(begin: -4, end: 4).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasAsset = (widget.assetImagePath ?? '').trim().isNotEmpty;

    return AnimatedBuilder(
      animation: _floatOffset,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _floatOffset.value),
          child: child,
        );
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              widget.accentColor.withValues(alpha: 0.12),
              AppColors.darkNavy.withValues(alpha: 0.06),
            ],
          ),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(
            color: AppColors.darkNavy.withValues(alpha: 0.08),
          ),
        ),
        child: hasAsset
            ? ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.asset(
                  widget.assetImagePath!,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => widget.mockup,
                ),
              )
            : widget.mockup,
      ),
    );
  }
}

class _MiniPhoneCard extends StatelessWidget {
  final Widget child;
  final Color backgroundColor;

  const _MiniPhoneCard({
    required this.child,
    this.backgroundColor = AppColors.white,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkNavy.withValues(alpha: 0.08),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }
}

// ─── CLIENT MOCKUPS ──────────────────────────────────────────────────────────

class ClientDiscoverMockup extends StatelessWidget {
  const ClientDiscoverMockup({super.key});

  @override
  Widget build(BuildContext context) {
    return _MiniPhoneCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: AppColors.inputFill,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Row(
              children: [
                Icon(Icons.search_rounded, size: 16, color: AppColors.textGray),
                SizedBox(width: 8),
                Text(
                  'Buscar barbearia ou serviço...',
                  style: TextStyle(fontSize: 12, color: AppColors.textGray),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _buildShopRow(
            name: 'Barbearia Dom Bigode',
            meta: '850 m • ★ 4,9',
            isOpen: true,
            isFavorite: true,
          ),
          const SizedBox(height: 8),
          _buildShopRow(
            name: 'Corte Fino Studio',
            meta: '1,4 km • ★ 4,8',
            isOpen: true,
            isFavorite: false,
          ),
        ],
      ),
    );
  }

  Widget _buildShopRow({
    required String name,
    required String meta,
    required bool isOpen,
    required bool isFavorite,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.scaffoldBg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF5B2C8E), Color(0xFF321B54)],
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.content_cut_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: AppColors.darkNavy,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Text(
                      meta,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textGray,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      isOpen ? '• Aberto' : '• Fechado',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: isOpen ? Colors.green.shade700 : Colors.red,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Icon(
            isFavorite ? Icons.favorite : Icons.favorite_border,
            size: 18,
            color: isFavorite ? Colors.red : AppColors.textHint,
          ),
        ],
      ),
    );
  }
}

class ClientBookingMockup extends StatelessWidget {
  const ClientBookingMockup({super.key});

  @override
  Widget build(BuildContext context) {
    return _MiniPhoneCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _serviceChip('Corte Degradê', 'R\$ 45 • 45 min', true),
          const SizedBox(height: 8),
          _serviceChip('Barba na Toalha', 'R\$ 30 • 30 min', true),
          const SizedBox(height: 12),
          const Text(
            'Horários disponíveis hoje',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: AppColors.darkNavy,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _slotPill('09:30', false),
              const SizedBox(width: 6),
              _slotPill('10:30', true),
              const SizedBox(width: 6),
              _slotPill('14:00', false),
              const SizedBox(width: 6),
              _slotPill('15:30', false),
            ],
          ),
        ],
      ),
    );
  }

  Widget _serviceChip(String title, String sub, bool selected) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: selected
            ? AppColors.darkNavy.withValues(alpha: 0.06)
            : AppColors.scaffoldBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: selected ? AppColors.darkNavy : Colors.grey.shade200,
        ),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 14,
            backgroundColor: AppColors.inputFill,
            child: Icon(
              Icons.content_cut_rounded,
              size: 14,
              color: AppColors.primaryOrange,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkNavy,
                  ),
                ),
                Text(
                  sub,
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.textGray,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            selected ? Icons.check_circle : Icons.radio_button_unchecked,
            size: 18,
            color: AppColors.primaryOrange,
          ),
        ],
      ),
    );
  }

  Widget _slotPill(String time, bool selected) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 7),
        decoration: BoxDecoration(
          color: selected ? AppColors.darkNavy : AppColors.inputFill,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          time,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: selected ? AppColors.white : AppColors.darkNavy,
          ),
        ),
      ),
    );
  }
}

class ClientPayOnSiteReminderMockup extends StatelessWidget {
  const ClientPayOnSiteReminderMockup({super.key});

  @override
  Widget build(BuildContext context) {
    return _MiniPhoneCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.orange.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.orange.shade200),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.storefront_rounded,
                  size: 22,
                  color: AppColors.primaryOrange,
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pagamento no local',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          color: AppColors.darkNavy,
                        ),
                      ),
                      Text(
                        'Pague direto na barbearia, sem taxas no app',
                        style: TextStyle(
                          fontSize: 10,
                          color: AppColors.textGray,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.check_circle_rounded,
                  size: 16,
                  color: AppColors.success,
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primaryOrange.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.notifications_active_outlined,
                  size: 20,
                  color: AppColors.primaryOrange,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Lembrete automático 1h antes',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          color: AppColors.darkNavy,
                        ),
                      ),
                      Text(
                        'Você nunca esquece seu horário marcado',
                        style: TextStyle(
                          fontSize: 10,
                          color: AppColors.textGray,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _quickBadge(Icons.place_outlined, 'Abrir Mapa', Colors.blue),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _quickBadge(Icons.chat_rounded, 'WhatsApp', Colors.green),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _quickBadge(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.scaffoldBg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.darkNavy,
            ),
          ),
        ],
      ),
    );
  }
}

class ClientStartChoiceMockup extends StatelessWidget {
  const ClientStartChoiceMockup({super.key});

  @override
  Widget build(BuildContext context) {
    return _MiniPhoneCard(
      backgroundColor: AppColors.darkNavy,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: const BoxDecoration(
              color: AppColors.primaryOrange,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.content_cut_rounded,
              color: AppColors.white,
              size: 30,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Tudo pronto para começar!',
            style: TextStyle(
              color: AppColors.white,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Crie sua conta para salvar favoritos, acompanhar agendamentos e avaliar barbearias — ou explore primeiro como visitante.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70, fontSize: 11, height: 1.4),
          ),
        ],
      ),
    );
  }
}

// ─── BARBER TOUR MOCKUPS ─────────────────────────────────────────────────────

class BarberPanelMockup extends StatelessWidget {
  const BarberPanelMockup({super.key});

  @override
  Widget build(BuildContext context) {
    return _MiniPhoneCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.green.shade200),
            ),
            child: Row(
              children: [
                Icon(Icons.storefront_rounded, color: Colors.green.shade700),
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Barbearia Aberta',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          color: AppColors.darkNavy,
                        ),
                      ),
                      Text(
                        'Automático pelo horário • Abra fora do horário se quiser',
                        style: TextStyle(fontSize: 10, color: AppColors.textGray),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.toggle_on_rounded, color: Colors.green.shade600, size: 28),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _counterBox('Pendentes', '2', Colors.orange.shade700),
              const SizedBox(width: 8),
              _counterBox('Confirmados', '5', Colors.blue.shade700),
              const SizedBox(width: 8),
              _counterBox('Concluídos', '4', Colors.green.shade700),
            ],
          ),
        ],
      ),
    );
  }

  Widget _counterBox(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.scaffoldBg,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              label,
              style: const TextStyle(fontSize: 10, color: AppColors.textGray),
            ),
          ],
        ),
      ),
    );
  }
}

class BarberAgendaMockup extends StatelessWidget {
  const BarberAgendaMockup({super.key});

  @override
  Widget build(BuildContext context) {
    return _MiniPhoneCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.darkNavy,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  '14:00',
                  style: TextStyle(
                    color: AppColors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Lucas Silva • Corte + Barba',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: AppColors.darkNavy,
                  ),
                ),
              ),
              Icon(Icons.chat_rounded, size: 18, color: Colors.green.shade700),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  decoration: BoxDecoration(
                    color: AppColors.darkNavy,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: const Text(
                    'Inicia às 14:00',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(
                  color: AppColors.primaryOrange.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: const Text(
                  '+ Encaixe',
                  style: TextStyle(
                    color: AppColors.primaryOrange,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Bloqueio automático contra conflitos de horário + No-show',
            style: TextStyle(fontSize: 10, color: AppColors.textGray),
          ),
        ],
      ),
    );
  }
}

class BarberFinanceMockup extends StatelessWidget {
  const BarberFinanceMockup({super.key});

  @override
  Widget build(BuildContext context) {
    return _MiniPhoneCard(
      backgroundColor: AppColors.darkNavy,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Faturamento da Semana',
            style: TextStyle(color: Colors.white70, fontSize: 11),
          ),
          const SizedBox(height: 4),
          const Text(
            'R\$ 1.480,00',
            style: TextStyle(
              color: AppColors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Comissão equipe (60%)',
                      style: TextStyle(color: Colors.white70, fontSize: 10),
                    ),
                    Text(
                      'R\$ 888,00',
                      style: TextStyle(
                        color: AppColors.primaryOrange,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Líquido da casa',
                      style: TextStyle(color: Colors.white70, fontSize: 10),
                    ),
                    Text(
                      'R\$ 592,00',
                      style: TextStyle(
                        color: Colors.greenAccent,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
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
}

class BarberCrmReviewsMockup extends StatelessWidget {
  const BarberCrmReviewsMockup({super.key});

  @override
  Widget build(BuildContext context) {
    return _MiniPhoneCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: AppColors.darkNavy.withValues(alpha: 0.1),
                child: const Text(
                  'LS',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: AppColors.darkNavy,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Lucas Silva  •  VIP',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        color: AppColors.darkNavy,
                      ),
                    ),
                    Text(
                      '6 visitas • R\$ 390,00',
                      style: TextStyle(fontSize: 10, color: AppColors.textGray),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.star_rounded, size: 16, color: Colors.amber),
              const Text(
                '5.0',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkNavy,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: AppColors.inputFill,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.sticky_note_2_outlined,
                  size: 14,
                  color: AppColors.primaryOrange,
                ),
                SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Nota: prefere degradê baixo na 0 + barba alinhada',
                    style: TextStyle(fontSize: 11, color: AppColors.darkNavy),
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

class BarberToolsMockup extends StatelessWidget {
  const BarberToolsMockup({super.key});

  @override
  Widget build(BuildContext context) {
    return _MiniPhoneCard(
      child: GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 2,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 2.3,
        children: [
          _toolTile(Icons.event_busy_outlined, 'Folgas', 'Bloqueie dias'),
          _toolTile(Icons.flash_on_rounded, 'Agendamento', 'Direto ou manual'),
          _toolTile(Icons.lock_clock_outlined, 'Cancelamento', 'Regra de horas'),
          _toolTile(Icons.share_outlined, 'Compartilhar', 'WhatsApp e Bio'),
        ],
      ),
    );
  }

  Widget _toolTile(IconData icon, String title, String sub) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.scaffoldBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.primaryOrange),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                    color: AppColors.darkNavy,
                  ),
                ),
                Text(
                  sub,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 9,
                    color: AppColors.textGray,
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
