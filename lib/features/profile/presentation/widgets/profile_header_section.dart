import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:barber_flow/core/presentation/widgets/app_network_image.dart';
import 'package:barber_flow/core/presentation/widgets/na_regua_ui.dart';
import 'package:barber_flow/core/services/location_service.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/core/theme/app_spacing.dart';
import 'package:barber_flow/core/theme/app_theme.dart';
import 'package:barber_flow/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:barber_flow/features/auth/presentation/bloc/auth_state.dart';

class ProfileHeaderSection extends StatelessWidget {
  const ProfileHeaderSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        final user = state is AuthSuccess ? state.user : null;
        final isGuest = user == null;
        final userName = (!isGuest && user.displayName.isNotEmpty)
            ? user.displayName
            : 'Visitante';
        final photoProvider = !isGuest
            ? AppImageHelper.imageProvider(user.photoUrl)
            : null;
        final role = isGuest
            ? 'Modo Visitante'
            : (user.role == 'barber' ? 'Barbeiro' : 'Cliente');
        final email = isGuest
            ? 'Entre para sincronizar seus agendamentos'
            : (user.email.isNotEmpty
                  ? user.email
                  : (user.phoneNumber != null && user.phoneNumber!.isNotEmpty
                        ? user.phoneNumber!
                        : 'Não informado'));

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      borderRadius: AppRadius.control,
                      color: AppColors.white.withValues(alpha: 0.1),
                      border: Border.all(
                        color: AppColors.primaryOrange,
                        width: 1.5,
                      ),
                      image: photoProvider != null
                          ? DecorationImage(
                              image: photoProvider,
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: photoProvider == null
                        ? const Icon(
                            Icons.person_rounded,
                            color: AppColors.white,
                            size: 34,
                          )
                        : null,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        NaReguaStatusTag(
                          label: role,
                          color: AppColors.primaryOrange,
                          solid: true,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          userName,
                          style: AppTheme.displayStyle(
                            color: AppColors.white,
                            fontSize: 23,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!isGuest)
                    Material(
                      color: Colors.white.withValues(alpha: 0.12),
                      borderRadius: AppRadius.control,
                      child: InkWell(
                        onTap: () => Navigator.pushNamed(context, '/account'),
                        borderRadius: AppRadius.control,
                        child: const Padding(
                          padding: EdgeInsets.all(9),
                          child: Icon(
                            Icons.edit_outlined,
                            color: AppColors.white,
                            size: 18,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  const Icon(
                    Icons.email_outlined,
                    color: AppColors.white,
                    size: 18,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      email,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    color: AppColors.white,
                    size: 18,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ValueListenableBuilder<String>(
                      valueListenable: LocationService.instance.displayLocation,
                      builder: (context, location, _) {
                        return Text(
                          location,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.white,
                            fontSize: 14,
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class BarberPatternOverlay extends StatelessWidget {
  const BarberPatternOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _EditorialProfileGridPainter(),
      child: const SizedBox.expand(),
    );
  }
}

class _EditorialProfileGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.05)
      ..strokeWidth = 1;

    canvas.drawLine(
      Offset(size.width - 32, 0),
      Offset(size.width - 32, size.height),
      linePaint,
    );
    canvas.drawLine(
      Offset(size.width - 64, 0),
      Offset(size.width - 64, size.height),
      linePaint,
    );

    final tickPaint = Paint()
      ..color = AppColors.primaryOrange.withValues(alpha: 0.35)
      ..strokeWidth = 1.5;
    for (int i = 0; i < 6; i++) {
      final y = 24.0 + i * 10;
      canvas.drawLine(
        Offset(size.width - 32, y),
        Offset(size.width - 24, y),
        tickPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
