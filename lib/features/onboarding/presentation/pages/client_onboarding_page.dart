import 'package:barber_flow/core/presentation/responsive/responsive_layout.dart';
import 'package:barber_flow/core/presentation/widgets/custom_button.dart';
import 'package:barber_flow/core/routes/app_router.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/features/onboarding/data/onboarding_storage.dart';
import 'package:barber_flow/features/onboarding/presentation/widgets/onboarding_mockup_widgets.dart';
import 'package:flutter/material.dart';

class ClientOnboardingSlideData {
  final String badge;
  final String title;
  final String description;
  final Widget mockup;
  final String? assetImagePath;

  const ClientOnboardingSlideData({
    required this.badge,
    required this.title,
    required this.description,
    required this.mockup,
    this.assetImagePath,
  });
}

class ClientOnboardingPage extends StatefulWidget {
  final bool isReplay;

  const ClientOnboardingPage({super.key, this.isReplay = false});

  @override
  State<ClientOnboardingPage> createState() => _ClientOnboardingPageState();
}

class _ClientOnboardingPageState extends State<ClientOnboardingPage> {
  final _pageController = PageController();
  int _currentPage = 0;

  static const List<ClientOnboardingSlideData> _slides = [
    ClientOnboardingSlideData(
      badge: '1 • Descubra',
      title: 'Encontre barbearias perto de você',
      description:
          'Veja distância real, avaliações verificadas, horário de funcionamento em tempo real e salve suas barbearias favoritas.',
      mockup: ClientDiscoverMockup(),
    ),
    ClientOnboardingSlideData(
      badge: '2 • Agende',
      title: 'Escolha serviços e horário sem fila',
      description:
          'Combine vários serviços no mesmo agendamento, escolha seu barbeiro preferido e veja apenas horários realmente livres.',
      mockup: ClientBookingMockup(),
    ),
    ClientOnboardingSlideData(
      badge: '3 • Facilidade',
      title: 'Pague no local, lembretes e mapa',
      description:
          'Pague diretamente na barbearia sem taxas no app, receba lembrete 1 hora antes do corte e abra a rota ou WhatsApp em um toque.',
      mockup: ClientPayOnSiteReminderMockup(),
    ),
    ClientOnboardingSlideData(
      badge: '4 • Vamos começar',
      title: 'Como você prefere entrar?',
      description:
          'Crie sua conta grátis para agendar, salvar favoritos e avaliar — ou explore as barbearias primeiro como visitante.',
      mockup: ClientStartChoiceMockup(),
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

  Future<void> _enterAsGuest() async {
    await OnboardingStorage.markClientOnboardingSeen();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRouter.home,
      (route) => false,
    );
  }

  Future<void> _openLogin() async {
    await OnboardingStorage.markClientOnboardingSeen();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRouter.home,
      (route) => false,
    );
    Navigator.pushNamed(context, AppRouter.login);
  }

  Future<void> _openRegister() async {
    await OnboardingStorage.markClientOnboardingSeen();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRouter.home,
      (route) => false,
    );
    Navigator.pushNamed(context, AppRouter.register, arguments: 'client');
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
              Row(
                children: [
                  const Icon(
                    Icons.content_cut_rounded,
                    color: AppColors.primaryOrange,
                    size: 20,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Na Régua',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: palette.textPrimary,
                    ),
                  ),
                ],
              ),
              if (!isLastPage)
                TextButton(
                  onPressed: () => _goToPage(_slides.length - 1),
                  child: Text(
                    'Pular',
                    style: TextStyle(
                      color: palette.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                )
              else if (widget.isReplay)
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    'Fechar',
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
                        fontSize: 24,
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
              if (!isLastPage)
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
                        text: 'Próximo',
                        onPressed: () => _goToPage(_currentPage + 1),
                      ),
                    ),
                  ],
                )
              else if (widget.isReplay)
                CustomButton(
                  text: 'Concluir guia',
                  onPressed: () => Navigator.pop(context),
                )
              else ...[
                CustomButton(
                  text: 'Criar minha conta',
                  onPressed: _openRegister,
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 50,
                  child: OutlinedButton(
                    onPressed: _openLogin,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: palette.brandPurple,
                      side: BorderSide(color: palette.brandPurple),
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Já tenho conta (Entrar)',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                TextButton(
                  onPressed: _enterAsGuest,
                  child: Text(
                    'Explorar como visitante',
                    style: TextStyle(
                      color: palette.textSecondary,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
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
