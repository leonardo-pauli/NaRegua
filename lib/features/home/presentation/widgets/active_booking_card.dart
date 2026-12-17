import 'package:flutter/material.dart';
import 'package:barber_flow/core/presentation/widgets/app_animations.dart';
import 'package:barber_flow/core/presentation/widgets/creative_ui_widgets.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/core/theme/app_spacing.dart';
import 'package:barber_flow/core/theme/app_theme.dart';
import 'package:barber_flow/core/utils/external_launcher.dart';
import 'package:barber_flow/features/booking/domain/entities/booking_entity.dart';

class ActiveBookingCard extends StatelessWidget {
  final BookingEntity activeBooking;

  const ActiveBookingCard({super.key, required this.activeBooking});

  @override
  Widget build(BuildContext context) {
    const months = [
      'Jan',
      'Fev',
      'Mar',
      'Abr',
      'Mai',
      'Jun',
      'Jul',
      'Ago',
      'Set',
      'Out',
      'Nov',
      'Dez',
    ];
    final date = activeBooking.selectedDate!;
    final monthName = months[date.month - 1];

    return BouncyTap(
      onTap: () {
        Navigator.pushNamed(context, '/my_bookings');
      },
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.darkNavy,
          borderRadius: AppRadius.card,
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.1),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(height: 3, color: AppColors.primaryOrange),
            Semantics(
              button: true,
              label:
                  'Agendamento em ${activeBooking.barberShop.name}, dia ${date.day} de $monthName às ${activeBooking.selectedTime}. Toque para ver detalhes.',
              excludeSemantics: true,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'PRÓXIMO AGENDAMENTO',
                                style: TextStyle(
                                  color: AppColors.orangeLight,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.3,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                activeBooking.barberShop.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: AppTheme.displayStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                  height: 1.15,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                activeBooking.barberShop.address,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.65),
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Material(
                          color: Colors.white.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                          child: InkWell(
                            onTap: () {
                              ExternalLauncher.openMaps(
                                context,
                                address: activeBooking.barberShop.address,
                                latitude: activeBooking.barberShop.latitude,
                                longitude: activeBooking.barberShop.longitude,
                              );
                            },
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                borderRadius:
                                    BorderRadius.circular(AppRadius.sm),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.14),
                                ),
                              ),
                              child: const Column(
                                children: [
                                  Icon(
                                    Icons.location_on_rounded,
                                    color: AppColors.orangeLight,
                                    size: 20,
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'Mapa',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TicketDivider(
                      notchColor: context.palette.scaffold,
                      dashColor: Colors.white.withValues(alpha: 0.22),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'HORÁRIO MARCADO',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.55),
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.0,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${date.day} $monthName, ${activeBooking.selectedTime}',
                              style: AppTheme.displayStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'TEMPO ESTIMADO',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.55),
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.0,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              activeBooking.formattedTotalDuration,
                              style: AppTheme.displayStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: AppColors.orangeLight,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    if (activeBooking.isOverduePending()) ...[
                      const SizedBox(height: 14),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.error.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                          border: Border.all(
                            color: AppColors.error.withValues(alpha: 0.55),
                          ),
                        ),
                        child: const Row(
                          children: [
                            Icon(
                              Icons.warning_amber_rounded,
                              color: Color(0xFFFFB4A9),
                              size: 16,
                            ),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Sem confirmação • O horário passou. Fale com a barbearia ou remarque.',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
