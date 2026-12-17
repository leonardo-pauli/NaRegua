import 'package:barber_flow/core/presentation/responsive/responsive_layout.dart';
import 'package:barber_flow/core/presentation/widgets/na_regua_ui.dart';
import 'package:barber_flow/core/presentation/widgets/custom_button.dart';
import 'package:barber_flow/core/routes/app_router.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/core/theme/app_spacing.dart';
import 'package:barber_flow/core/theme/app_theme.dart';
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

  Future<void> _openRegister({String role = 'client'}) async {
    await OnboardingStorage.markClientOnboardingSeen();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRouter.home,
      (route) => false,
    );
    Navigator.pushNamed(context, AppRouter.register, arguments: role);
  }

  Widget _buildDesktopWelcome(BuildContext context) {
    final palette = context.palette;

    return Scaffold(
      backgroundColor: palette.scaffold,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 940),
            child: Container(
              decoration: BoxDecoration(
                color: palette.surface,
                borderRadius: AppRadius.card,
                border: Border.all(color: palette.border),
              ),
              clipBehavior: Clip.antiAlias,
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Left editorial brand showcase
                    Expanded(
                      flex: 6,
                      child: Container(
                        decoration: const BoxDecoration(
                          color: AppColors.deepPlum,
                          border: Border(
                            right: BorderSide(
                              color: AppColors.primaryOrange,
                              width: 3,
                            ),
                          ),
                        ),
                        padding: const EdgeInsets.all(44),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const NaReguaLogo(height: 36),
                            const SizedBox(height: 40),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    SizedBox(
                                      width: 18,
                                      child: Divider(
                                        color: AppColors.primaryOrange,
                                        thickness: 2,
                                      ),
                                    ),
                                    SizedBox(width: 10),
                                    Text(
                                      'BEM-VINDO AO NA RÉGUA',
                                      style: TextStyle(
                                        color: AppColors.orangeLight,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 1.5,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'Seu corte no horário certo, direto pelo navegador.',
                                  style: AppTheme.displayStyle(
                                    color: Colors.white,
                                    fontSize: 32,
                                    fontWeight: FontWeight.w700,
                                    height: 1.12,
                                    letterSpacing: -0.8,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                const Text(
                                  'Descubra barbearias próximas, compare serviços e reserve seu horário em poucos cliques — sem fila e com pagamento no local.',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 14.5,
                                    height: 1.6,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 36),
                            Container(
                              padding: const EdgeInsets.only(top: 20),
                              decoration: BoxDecoration(
                                border: Border(
                                  top: BorderSide(
                                    color: Colors.white.withValues(alpha: 0.12),
                                  ),
                                ),
                              ),
                              child: const Row(
                                children: [
                                  _WelcomeHighlight(label: 'Agenda ao vivo'),
                                  SizedBox(width: 20),
                                  _WelcomeHighlight(label: 'Pagamento no local'),
                                  SizedBox(width: 20),
                                  _WelcomeHighlight(label: 'Avaliações reais'),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Right action panel
                    Expanded(
                      flex: 5,
                      child: Padding(
                        padding: const EdgeInsets.all(44),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'COMO DESEJA COMEÇAR?',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.4,
                                color: palette.brandOrange,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Escolha como quer entrar',
                              style: AppTheme.displayStyle(
                                color: palette.textPrimary,
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.4,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Você pode entrar na sua conta agora ou explorar as barbearias da sua região como visitante.',
                              style: TextStyle(
                                fontSize: 13.5,
                                height: 1.5,
                                color: palette.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 28),
                            CustomButton(
                              text: 'Entrar na minha conta',
                              onPressed: _openLogin,
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              height: 50,
                              child: OutlinedButton(
                                onPressed: () => _openRegister(role: 'client'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: palette.textPrimary,
                                  side: BorderSide(color: palette.border),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: AppRadius.control,
                                  ),
                                ),
                                child: const Text(
                                  'Criar conta gratuita',
                                  style: TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            Row(
                              children: [
                                Expanded(
                                  child: Divider(color: palette.border),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  child: Text(
                                    'ou',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: palette.textMuted,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Divider(color: palette.border),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            SizedBox(
                              height: 48,
                              child: OutlinedButton.icon(
                                onPressed: _enterAsGuest,
                                icon: Icon(
                                  Icons.explore_outlined,
                                  size: 18,
                                  color: palette.brandOrange,
                                ),
                                label: Text(
                                  'Explorar como visitante',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: palette.textPrimary,
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: palette.scaffold,
                                  side: BorderSide(color: palette.border),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: AppRadius.control,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),
                            Center(
                              child: TextButton(
                                onPressed: () => _openRegister(role: 'barber'),
                                child: Text(
                                  'É dono de barbearia? Cadastre seu espaço',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: palette.brandOrange,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isLastPage = _currentPage == _slides.length - 1;
    final isDesktopWeb = ResponsiveLayout.isDesktopWeb(context);

    if (isDesktopWeb && !widget.isReplay) {
      return _buildDesktopWelcome(context);
    }

    final contentColumn = Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 16, 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const NaReguaLogo(height: 26, onDarkSurface: false),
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

class _WelcomeHighlight extends StatelessWidget {
  final String label;

  const _WelcomeHighlight({required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 6,
          height: 6,
          color: AppColors.primaryOrange,
        ),
        const SizedBox(width: 7),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
