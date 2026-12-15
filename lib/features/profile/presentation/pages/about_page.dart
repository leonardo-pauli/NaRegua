import 'dart:math';
import 'package:flutter/material.dart';
import 'package:barber_flow/core/presentation/widgets/app_icons.dart';
import 'package:barber_flow/core/theme/app_colors.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Scaffold(
      backgroundColor: AppColors.darkNavy,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: AppColors.white),
        title: const Text(
          'Sobre',
          style: TextStyle(
            color: AppColors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Stack(
        children: [
          // Background Pattern
          const _BarberPatternOverlay(),

          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Logo section
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.white, width: 3),
                      ),
                      child: AppIcons.scissorsComb(
                        size: 64,
                        color: AppColors.white,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Na Régua',
                      style: TextStyle(
                        color: AppColors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              // Bottom Card
              Container(
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                ),
                padding: const EdgeInsets.all(24.0),
                child: SafeArea(
                  top: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Sobre o Na Régua',
                        style: TextStyle(
                          color: palette.textPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '"Na Régua: A melhor solução para agendamentos em barbearias." Quer uma experiência prática e moderna ao cuidar do seu visual? O Na Régua conecta você aos melhores profissionais com agilidade, permitindo buscar, escolher serviços e agendar seu horário de forma rápida e sem filas.',
                        style: TextStyle(
                          color: palette.textSecondary,
                          fontSize: 14,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Avaliação',
                        style: TextStyle(
                          color: palette.textSecondary,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Avalie o nosso aplicativo',
                            style: TextStyle(
                              color: palette.textPrimary,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Icon(
                            Icons.chevron_right,
                            color: palette.textSecondary,
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),
                      // Back Button
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryOrange,
                          foregroundColor: AppColors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text(
                          'Voltar',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Overlay decorativo com ícones de barbearia (reutilizado)
class _BarberPatternOverlay extends StatelessWidget {
  const _BarberPatternOverlay();

  static const _icons = [
    Icons.content_cut,
    Icons.brush_outlined,
    Icons.air_outlined,
    Icons.auto_fix_high,
    Icons.face_retouching_natural,
    Icons.spa_outlined,
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final random = Random(42);

        return Stack(
          children: List.generate(24, (i) {
            final icon = _icons[i % _icons.length];
            final left = random.nextDouble() * (constraints.maxWidth - 40);
            final top = random.nextDouble() * (constraints.maxHeight - 40);
            final rotation = (random.nextDouble() - 0.5) * 1.6;
            final size = 24.0 + random.nextDouble() * 24;
            final opacity = 0.03 + random.nextDouble() * 0.05;

            return Positioned(
              left: left,
              top: top,
              child: Transform.rotate(
                angle: rotation,
                child: Icon(
                  icon,
                  size: size,
                  color: Colors.white.withValues(alpha: opacity),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}
