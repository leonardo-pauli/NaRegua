import 'package:barber_flow/core/presentation/responsive/responsive_layout.dart';
import 'package:barber_flow/core/presentation/widgets/custom_button.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/features/onboarding/data/onboarding_storage.dart';
import 'package:barber_flow/features/onboarding/presentation/widgets/onboarding_mockup_widgets.dart';
import 'package:flutter/material.dart';

class BarberTourSlideData {
  final String badge;
  final String title;
  final String description;
  final Widget mockup;
  final String? assetImagePath;

  const BarberTourSlideData({
    required this.badge,
    required this.title,
    required this.description,
    required this.mockup,
    this.assetImagePath,
  });
}

class BarberTourPage extends StatefulWidget {
  final String userId;
  final String shopName;
  final VoidCallback? onCompleted;
  final bool isReplay;

  const BarberTourPage({
    super.key,
    required this.userId,
    required this.shopName,
    this.onCompleted,
    this.isReplay = false,
  });

  @override
  State<BarberTourPage> createState() => _BarberTourPageState();
}

class _BarberTourPageState extends State<BarberTourPage> {
  final _pageController = PageController();
  int _currentPage = 0;

  static const List<BarberTourSlideData> _slides = [
    BarberTourSlideData(
      badge: '1 • Painel ao Vivo',
      title: 'Sua barbearia no piloto automático',
      description:
          'A abertura e o fechamento seguem automaticamente seus horários — e você pode abrir fora do horário ou pausar quando precisar, acompanhando todos os atendimentos do dia.',
      mockup: BarberPanelMockup(),
    ),
    BarberTourSlideData(
      badge: '2 • Agenda Inteligente',
      title: 'Zero conflito de horários e encaixe rápido',
      description:
          'Confirme, inicie, conclua, remarque ou registre No-show direto no card. Também dá para lançar encaixes manuais de clientes que chamarem no WhatsApp.',
      mockup: BarberAgendaMockup(),
    ),
    BarberTourSlideData(
      badge: '3 • Financeiro e Equipe',
      title: 'Faturamento e comissões sem planilhas',
      description:
          'Acompanhe o caixa por dia, semana ou mês, ticket médio e o repasse automático de comissão (%) de cada barbeiro da sua equipe.',
      mockup: BarberFinanceMockup(),
    ),
    BarberTourSlideData(
      badge: '4 • Clientes e Avaliações',
      title: 'Fidelize seus clientes com histórico real',
      description:
          'Acesse a lista de clientes com selo VIP, total gasto, anotações internas de cada corte e responda às avaliações deixadas após os atendimentos.',
      mockup: BarberCrmReviewsMockup(),
    ),
    BarberTourSlideData(
      badge: '5 • Folgas, Regras e Divulgação',
      title: 'Tudo pronto para receber clientes',
      description:
          'Cadastre folgas pontuais, defina se quer agendamento direto ou confirmação manual, configure a política de cancelamento e compartilhe o link da sua barbearia no WhatsApp e Instagram.',
      mockup: BarberToolsMockup(),
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToPage(int index) {
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _finishTour() async {
    await OnboardingStorage.markBarberTourSeen(widget.userId);
    if (!mounted) return;
    if (widget.onCompleted != null) {
      widget.onCompleted!();
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isLastPage = _currentPage == _slides.length - 1;
    final isDesktopWeb = ResponsiveLayout.isDesktopWeb(context);

    final contentColumn = Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 16, 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.darkNavy,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Guia do Barbeiro',
                        style: TextStyle(
                          color: AppColors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        widget.shopName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: palette.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: _finishTour,
                child: Text(
                  widget.isReplay ? 'Fechar' : 'Pular',
                  style: TextStyle(
                    color: palette.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: PageView.builder(
            controller: _pageController,
            itemCount: _slides.length,
            onPageChanged: (index) => setState(() => _currentPage = index),
            itemBuilder: (context, index) {
              final slide = _slides[index];
              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    OnboardingVisualStage(
                      mockup: slide.mockup,
                      assetImagePath: slide.assetImagePath,
                      accentColor: AppColors.darkNavy,
                    ),
                    const SizedBox(height: 28),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primaryOrange.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        slide.badge,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: palette.brandOrange,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      slide.title,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                        color: palette.textPrimary,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      slide.description,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: palette.textSecondary,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_slides.length, (index) {
                  final active = index == _currentPage;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: active ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: active ? AppColors.primaryOrange : palette.border,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  if (_currentPage > 0) ...[
                    SizedBox(
                      height: 52,
                      child: OutlinedButton(
                        onPressed: () => _goToPage(_currentPage - 1),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: palette.brandPurple,
                          side: BorderSide(color: palette.brandPurple),
                          minimumSize: const Size(0, 52),
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text(
                          'Voltar',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: CustomButton(
                      text: isLastPage
                          ? (widget.isReplay
                                ? 'Concluir guia'
                                : 'Ir para meu Painel')
                          : 'Próximo',
                      onPressed: isLastPage
                          ? _finishTour
                          : () => _goToPage(_currentPage + 1),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );

    if (isDesktopWeb) {
      return Scaffold(
        backgroundColor: palette.scaffold,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 660, maxHeight: 740),
              child: Container(
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: palette.border),
                  boxShadow: [
                    BoxShadow(
                      color: palette.cardShadow,
                      blurRadius: 28,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: contentColumn,
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: palette.scaffold,
      body: SafeArea(child: contentColumn),
    );
  }
}
