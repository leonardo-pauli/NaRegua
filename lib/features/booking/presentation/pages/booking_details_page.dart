import 'package:flutter/material.dart';
import 'package:barber_flow/core/di/injection_container.dart';
import 'package:barber_flow/core/presentation/responsive/responsive_layout.dart';
import 'package:barber_flow/core/presentation/widgets/web_client_navbar.dart';
import 'package:barber_flow/core/presentation/widgets/app_icons.dart';
import 'package:barber_flow/core/presentation/widgets/app_network_image.dart';
import 'package:barber_flow/core/presentation/widgets/app_refresh_indicator.dart';
import 'package:barber_flow/core/presentation/widgets/creative_ui_widgets.dart';
import 'package:barber_flow/core/services/notification_service.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/core/utils/external_launcher.dart';
import 'package:barber_flow/features/barber/domain/usecases/update_appointment_status.dart';
import 'package:barber_flow/features/booking/domain/entities/booking_entity.dart';
import 'package:barber_flow/features/booking/presentation/state/booking_state.dart';

class BookingDetailsPage extends StatelessWidget {
  final BookingEntity booking;

  const BookingDetailsPage({super.key, required this.booking});

  void _onCancel(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Cancelar Agendamento'),
        content: const Text(
          'Tem certeza de que deseja cancelar este agendamento? Esta ação não pode ser desfeita.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Não', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () async {
              bookingStore.cancelBooking(booking.id);
              Navigator.pop(context);
              Navigator.pop(context);
              await NotificationService.instance.cancelAppointmentReminder(
                booking.id,
              );
              if (sl.isRegistered<UpdateAppointmentStatus>()) {
                await sl<UpdateAppointmentStatus>()(
                  UpdateAppointmentStatusParams(
                    appointmentId: booking.id,
                    status: BookingStatus.cancelled,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text(
              'Sim, Cancelar',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  BookingEntity _resolveBooking(List<BookingEntity> bookings) {
    for (final item in bookings) {
      if (item.id == booking.id) return item;
    }
    return booking;
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<BookingEntity>>(
      valueListenable: bookingStore,
      builder: (context, bookings, _) {
        final palette = context.palette;
        final currentBooking = _resolveBooking(bookings);
        final date = currentBooking.selectedDate!;
        final time = currentBooking.selectedTime!;

        return Scaffold(
          backgroundColor: palette.scaffold,
          appBar: ResponsiveLayout.isDesktopWeb(context)
              ? const WebDesktopPageBar(
                  title: 'Detalhes do Agendamento',
                  backLabel: 'Agendamentos',
                )
              : AppBar(
                  backgroundColor: palette.scaffold,
                  elevation: 0,
                  leading: IconButton(
                    icon: Icon(Icons.arrow_back, color: palette.textPrimary),
                    onPressed: () => Navigator.pop(context),
                  ),
                  title: Text(
                    'Detalhes do Agendamento',
                    style: TextStyle(
                      color: palette.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  centerTitle: true,
                ),
          body: AppRefreshIndicator(
            onRefresh: bookingStore.refresh,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(24),
              child: WebContentContainer(
                maxWidth: ResponsiveLayout.maxFormWidth,
                child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 40,
                          backgroundColor: palette.surfaceElevated,
                          backgroundImage: AppImageHelper.imageProvider(
                            currentBooking.barberShop.imageUrl,
                          ),
                          onBackgroundImageError:
                              AppImageHelper.imageProvider(
                                    currentBooking.barberShop.imageUrl,
                                  ) !=
                                  null
                              ? (_, _) {}
                              : null,
                          child:
                              AppImageHelper.imageProvider(
                                    currentBooking.barberShop.imageUrl,
                                  ) ==
                                  null
                              ? const Icon(
                                  Icons.storefront,
                                  size: 40,
                                  color: AppColors.primaryOrange,
                                )
                              : null,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          currentBooking.barberShop.name,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: palette.textPrimary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          currentBooking.barberShop.address,
                          style: TextStyle(
                            fontSize: 14,
                            color: palette.textSecondary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () {
                                  ExternalLauncher.openMaps(
                                    context,
                                    address: currentBooking.barberShop.address,
                                    latitude:
                                        currentBooking.barberShop.latitude,
                                    longitude:
                                        currentBooking.barberShop.longitude,
                                  );
                                },
                                icon: const Icon(
                                  Icons.location_on_rounded,
                                  color: Colors.blue,
                                ),
                                label: const Text('Abrir Mapa'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: palette.textPrimary,
                                  side: BorderSide(color: palette.border),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () {
                                  ExternalLauncher.openWhatsApp(
                                    context,
                                    phoneNumber:
                                        currentBooking.barberShop.phoneNumber,
                                    message:
                                        'Olá! Tenho um agendamento na ${currentBooking.barberShop.name} (${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')} às $time).',
                                  );
                                },
                                icon: AppIcons.whatsapp(size: 18),
                                label: const Text('WhatsApp'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: palette.textPrimary,
                                  side: BorderSide(color: palette.border),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (currentBooking.isOverduePending()) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: context.isDarkMode
                            ? Colors.red.shade900.withValues(alpha: 0.35)
                            : Colors.red.shade50,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: context.isDarkMode
                              ? Colors.red.shade400.withValues(alpha: 0.45)
                              : Colors.red.shade200,
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.warning_amber_rounded,
                            size: 20,
                            color: context.isDarkMode
                                ? Colors.red.shade200
                                : Colors.red.shade700,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'A barbearia não confirmou este agendamento antes do horário marcado. Fale pelo WhatsApp ou remarque.',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: context.isDarkMode
                                    ? Colors.red.shade200
                                    : Colors.red.shade800,
                                height: 1.35,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                  Text(
                    'Informações',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: palette.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: palette.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: palette.border),
                    ),
                    child: Column(
                      children: [
                        _buildRow(
                          palette,
                          currentBooking.selectedServices.length > 1
                              ? 'Serviços'
                              : 'Serviço',
                          currentBooking.servicesSummary,
                        ),
                        const Divider(height: 24),
                        _buildRow(
                          palette,
                          'Duração',
                          currentBooking.formattedTotalDuration,
                        ),
                        if (!currentBooking.barberShop.isSoloBarber) ...[
                          const Divider(height: 24),
                          _buildRow(
                            palette,
                            'Profissional',
                            currentBooking.professionalLabel,
                          ),
                        ],
                        const Divider(height: 24),
                        _buildRow(
                          palette,
                          'Data',
                          '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}',
                        ),
                        const Divider(height: 24),
                        _buildRow(palette, 'Horário', time),
                        if (currentBooking.notes != null &&
                            currentBooking.notes!.isNotEmpty) ...[
                          const Divider(height: 24),
                          _buildRow(
                            palette,
                            'Observações',
                            currentBooking.notes!,
                          ),
                        ],
                        const SizedBox(height: 10),
                        TicketDivider(
                          notchColor: palette.scaffold,
                          dashColor: palette.border,
                        ),
                        const SizedBox(height: 10),
                        _buildRow(
                          palette,
                          'Status',
                          currentBooking.statusLabel(),
                          valueColor: currentBooking.isOverduePending()
                              ? Colors.redAccent
                              : currentBooking.status == BookingStatus.cancelled
                              ? Colors.red.shade400
                              : currentBooking.status == BookingStatus.noShow
                              ? Colors.amber.shade700
                              : AppColors.success,
                        ),
                        const Divider(height: 24),
                        _buildRow(
                          palette,
                          'Pagamento',
                          'No local (na barbearia)',
                          valueColor: palette.textPrimary,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (currentBooking.isActive) ...[
                    _buildCancellationPolicySection(context, currentBooking),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed:
                            currentBooking.canRescheduleWithPolicy(
                              DateTime.now(),
                            )
                            ? () {
                                Navigator.pushNamed(
                                  context,
                                  '/booking_reschedule',
                                  arguments: currentBooking,
                                );
                              }
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryOrange,
                          disabledBackgroundColor: palette.border,
                          disabledForegroundColor: palette.textMuted,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Text(
                          'Remarcar Horário',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color:
                                currentBooking.canRescheduleWithPolicy(
                                  DateTime.now(),
                                )
                                ? Colors.white
                                : palette.textMuted,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: OutlinedButton(
                        onPressed:
                            currentBooking.canCancelWithPolicy(DateTime.now())
                            ? () => _onCancel(context)
                            : null,
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(
                            color:
                                currentBooking.canCancelWithPolicy(
                                  DateTime.now(),
                                )
                                ? Colors.red.shade400
                                : palette.border,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Text(
                          'Cancelar Agendamento',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color:
                                currentBooking.canCancelWithPolicy(
                                  DateTime.now(),
                                )
                                ? Colors.red.shade400
                                : palette.textMuted,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCancellationPolicySection(
    BuildContext context,
    BookingEntity currentBooking,
  ) {
    final palette = context.palette;
    final minHours = currentBooking.barberShop.cancellationPolicyHours;
    if (minHours <= 0) return const SizedBox.shrink();

    final canCancel = currentBooking.canCancelWithPolicy(DateTime.now());
    final accent = canCancel ? Colors.blue.shade400 : AppColors.primaryOrange;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accent.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            canCancel ? Icons.info_outline : Icons.lock_clock_outlined,
            size: 18,
            color: accent,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              canCancel
                  ? 'Cancelamento e remarcação pelo app liberados até ${minHours}h antes do horário agendado.'
                  : 'Prazo para cancelar ou remarcar pelo app encerrado (mínimo ${minHours}h antes). Caso precise alterar, fale com a barbearia pelo WhatsApp.',
              style: TextStyle(
                fontSize: 12,
                height: 1.35,
                color: palette.textPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRow(
    AppPalette palette,
    String label,
    String value, {
    Color? valueColor,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(color: palette.textSecondary, fontSize: 14),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: valueColor ?? palette.textPrimary,
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }
}
