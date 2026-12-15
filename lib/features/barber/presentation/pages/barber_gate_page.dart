import 'package:barber_flow/core/presentation/widgets/app_refresh_indicator.dart';
import 'package:barber_flow/core/presentation/widgets/custom_button.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/features/auth/domain/entities/user_entity.dart';
import 'package:barber_flow/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:barber_flow/features/auth/presentation/bloc/auth_event.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_shop_bloc.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_shop_event.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_shop_state.dart';
import 'package:barber_flow/features/barber/presentation/pages/barber_onboarding_page.dart';
import 'package:barber_flow/features/barber/presentation/pages/barber_shell_page.dart';
import 'package:barber_flow/features/onboarding/data/onboarding_storage.dart';
import 'package:barber_flow/features/onboarding/presentation/pages/barber_tour_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class BarberGatePage extends StatefulWidget {
  final UserEntity user;

  const BarberGatePage({super.key, required this.user});

  @override
  State<BarberGatePage> createState() => _BarberGatePageState();
}

class _BarberGatePageState extends State<BarberGatePage> {
  bool _tourCheckLoaded = false;
  bool _hasSeenBarberTour = true;

  @override
  void initState() {
    super.initState();
    _ensureLoaded();
    _loadTourStatus();
  }

  @override
  void didUpdateWidget(covariant BarberGatePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.user.uid != widget.user.uid) {
      context.read<BarberShopBloc>().add(LoadMyBarberShopEvent(widget.user.uid));
      _loadTourStatus();
    }
  }

  Future<void> _loadTourStatus() async {
    final seen = await OnboardingStorage.hasSeenBarberTour(widget.user.uid);
    if (!mounted) return;
    setState(() {
      _hasSeenBarberTour = seen;
      _tourCheckLoaded = true;
    });
  }

  void _ensureLoaded() {
    final bloc = context.read<BarberShopBloc>();
    if (bloc.state is BarberShopInitial) {
      bloc.add(LoadMyBarberShopEvent(widget.user.uid));
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return BlocBuilder<BarberShopBloc, BarberShopState>(
      builder: (context, state) {
        if (state is BarberShopLoaded) {
          if (!_tourCheckLoaded) {
            return Scaffold(
              backgroundColor: palette.scaffold,
              body: const Center(
                child: CircularProgressIndicator(color: AppColors.primaryOrange),
              ),
            );
          }
          if (!_hasSeenBarberTour) {
            return BarberTourPage(
              userId: widget.user.uid,
              shopName: state.profile.name,
              onCompleted: () {
                if (mounted) {
                  setState(() => _hasSeenBarberTour = true);
                }
              },
            );
          }
          return BarberShellPage(profile: state.profile);
        }

        if (state is BarberShopNeedsOnboarding) {
          return BarberOnboardingPage(user: widget.user);
        }

        if (state is BarberShopError) {
          return Scaffold(
            backgroundColor: palette.scaffold,
            body: SafeArea(
              child: AppRefreshIndicator(
                onRefresh: () =>
                    context.read<BarberShopBloc>().refresh(widget.user.uid),
                child: ScrollableRefreshEmpty(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Icon(
                          Icons.wifi_off_rounded,
                          size: 56,
                          color: AppColors.primaryOrange,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Não foi possível carregar sua barbearia',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: palette.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          state.message,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            color: palette.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 28),
                        CustomButton(
                          text: 'Tentar novamente',
                          onPressed: () {
                            context.read<BarberShopBloc>().add(
                              LoadMyBarberShopEvent(widget.user.uid),
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                        TextButton(
                          onPressed: () {
                            context.read<AuthBloc>().add(const SignOutEvent());
                          },
                          child: Text(
                            'Sair da conta',
                            style: TextStyle(
                              color: palette.textSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        }

        return Scaffold(
          backgroundColor: palette.scaffold,
          body: const Center(
            child: CircularProgressIndicator(color: AppColors.primaryOrange),
          ),
        );
      },
    );
  }
}
