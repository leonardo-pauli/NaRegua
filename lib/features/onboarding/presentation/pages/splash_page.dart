import 'dart:async';

import 'package:barber_flow/core/presentation/widgets/na_regua_ui.dart';
import 'package:barber_flow/core/routes/app_router.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:barber_flow/features/auth/presentation/bloc/auth_state.dart';
import 'package:barber_flow/features/onboarding/data/onboarding_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SplashPage extends StatefulWidget {
  final Duration minimumDuration;
  final Future<bool> Function()? hasSeenOnboardingCheck;

  const SplashPage({
    super.key,
    this.minimumDuration = const Duration(milliseconds: 1500),
    this.hasSeenOnboardingCheck,
  });

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;
  late final Animation<Offset> _slideAnimation;

  bool _minimumTimeElapsed = false;
  bool _navigated = false;
  Timer? _minTimer;
  Timer? _fallbackTimer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    );
    _scaleAnimation = Tween<double>(begin: 0.78, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.25),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );

    _controller.forward();

    _minTimer = Timer(widget.minimumDuration, () {
      _minimumTimeElapsed = true;
      _tryNavigate();
    });

    // Guarantee splash never gets stuck even if auth stream is delayed.
    _fallbackTimer = Timer(
      widget.minimumDuration + const Duration(milliseconds: 1500),
      () {
        _minimumTimeElapsed = true;
        _navigateNext(isAuthenticated: false);
      },
    );
  }

  @override
  void dispose() {
    _minTimer?.cancel();
    _fallbackTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _tryNavigate() {
    if (!_minimumTimeElapsed || _navigated || !mounted) return;
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthSuccess) {
      _navigateNext(isAuthenticated: true);
    } else if (authState is AuthUnauthenticated || authState is AuthError) {
      _navigateNext(isAuthenticated: false);
    }
  }

  Future<void> _navigateNext({required bool isAuthenticated}) async {
    if (_navigated || !mounted) return;
    _navigated = true;
    _minTimer?.cancel();
    _fallbackTimer?.cancel();

    if (isAuthenticated) {
      Navigator.pushReplacementNamed(context, AppRouter.home);
      return;
    }

    final checkSeen = widget.hasSeenOnboardingCheck ??
        OnboardingStorage.hasSeenClientOnboarding;
    final seen = await checkSeen();
    if (!mounted) return;

    Navigator.pushReplacementNamed(
      context,
      seen ? AppRouter.home : AppRouter.clientOnboarding,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (_, _) => _tryNavigate(),
      child: Scaffold(
        backgroundColor: AppColors.deepPlum,
        body: Container(
          width: double.infinity,
          height: double.infinity,
          color: AppColors.deepPlum,
          child: SafeArea(
            child: Column(
              children: [
                const Spacer(),
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: ScaleTransition(
                    scale: _scaleAnimation,
                    child: const NaReguaLogo(height: 68),
                  ),
                ),
                const SizedBox(height: 18),
                SlideTransition(
                  position: _slideAnimation,
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: const Text(
                      'Seu corte no horário certo',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.only(bottom: 36),
                  child: SizedBox(
                    width: 120,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(2),
                      child: LinearProgressIndicator(
                        minHeight: 3,
                        backgroundColor: Colors.white.withValues(alpha: 0.14),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.primaryOrange,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
