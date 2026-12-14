import 'package:flutter/material.dart';
import 'package:barber_flow/core/di/injection_container.dart';
import 'package:barber_flow/core/presentation/widgets/app_network_image.dart';
import 'package:barber_flow/core/presentation/widgets/app_refresh_indicator.dart';
import 'package:barber_flow/core/services/notification_service.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/core/utils/external_launcher.dart';
import 'package:barber_flow/features/barber/domain/usecases/update_appointment_status.dart';
import 'package:barber_flow/features/booking/domain/entities/booking_entity.dart';
import 'package:barber_flow/features/booking/presentation/state/booking_state.dart';
import 'package:barber_flow/features/booking/presentation/widgets/pix_copy_card.dart';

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
        final currentBooking = _resolveBooking(bookings);
        final date = currentBooking.selectedDate!;
        final time = currentBooking.selectedTime!;

        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.black),
              onPressed: () => Navigator.pop(context),
            ),
            title: const Text(
              'Detalhes do Agendamento',
              style: TextStyle(
                color: Colors.black,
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 40,
                          backgroundColor: AppColors.scaffoldBg,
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
                          child: AppImageHelper.imageProvider(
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
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppColors.darkNavy,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          currentBooking.barberShop.address,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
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
                                  Icons.place,
                                  color: Colors.blue,
                                ),
                                label: const Text('Abrir Mapa'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.darkNavy,
                                  side: BorderSide(color: Colors.grey[300]!),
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
                                icon: const Icon(
                                  Icons.chat,
                                  color: Color(0xFF25D366),
                                ),
                                label: const Text('WhatsApp'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.darkNavy,
                                  side: BorderSide(color: Colors.grey[300]!),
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
                  const SizedBox(height: 32),
                  const Text(
                    'Informações',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkNavy,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey[200]!),
                    ),
                    child: Column(
                      children: [
                        _buildRow(
                          currentBooking.selectedServices.length > 1
                              ? 'Serviços'
                              : 'Serviço',
                          currentBooking.servicesSummary,
                        ),
                        const Divider(height: 24),
                        _buildRow(
                          'Duração',
                          currentBooking.formattedTotalDuration,
                        ),
                        if (!currentBooking.barberShop.isSoloBarber) ...[
                          const Divider(height: 24),
                          _buildRow(
                            'Profissional',
                            currentBooking.professionalLabel,
                          ),
                        ],
                        const Divider(height: 24),
                        _buildRow(
                          'Data',
                          '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}',
                        ),
                        const Divider(height: 24),
                        _buildRow('Horário', time),
                        if (currentBooking.notes != null &&
                            currentBooking.notes!.isNotEmpty) ...[
                          const Divider(height: 24),
                          _buildRow('Observações', currentBooking.notes!),
                        ],
                        const Divider(height: 24),
                        _buildRow(
                          'Status',
                          currentBooking.status.label,
                          valueColor:
                              currentBooking.status == BookingStatus.cancelled
                              ? Colors.red
                              : currentBooking.status == BookingStatus.noShow
                              ? Colors.brown
                              : Colors.green,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (currentBooking.isActive) ...[
                    if (currentBooking.paymentMethod == 'pix' &&
                        currentBooking.barberShop.hasPixKey) ...[
                      PixCopyCard(
                        pixKey: currentBooking.barberShop.pixKey,
                        merchantName:
                            currentBooking.barberShop.pixHolderName.isNotEmpty
                            ? currentBooking.barberShop.pixHolderName
                            : currentBooking.barberShop.name,
                        amount: currentBooking.totalPrice,
                        txId: currentBooking.id,
                        barbershopPhone: currentBooking.barberShop.phoneNumber,
                      ),
                      const SizedBox(height: 16),
                    ],
                    _buildCancellationPolicySection(context, currentBooking),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pushNamed(
                            context,
                            '/booking_reschedule',
                            arguments: currentBooking,
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.darkNavy,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: const Text(
                          'Remarcar Horário',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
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
                                ? Colors.red
                                : Colors.grey.shade300,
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
                                ? Colors.red
                                : Colors.grey,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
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
    final minHours = currentBooking.barberShop.cancellationPolicyHours;
    if (minHours <= 0) return const SizedBox.shrink();

    final canCancel = currentBooking.canCancelWithPolicy(DateTime.now());
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: canCancel ? Colors.blue.shade50 : Colors.orange.shade50,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: canCancel ? Colors.blue.shade100 : Colors.orange.shade200,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            canCancel ? Icons.info_outline : Icons.lock_clock_outlined,
            size: 18,
            color: canCancel ? Colors.blue.shade700 : Colors.orange.shade800,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              canCancel
                  ? 'Cancelamento pelo app liberado até ${minHours}h antes do horário agendado.'
                  : 'Prazo de cancelamento pelo app encerrado (mínimo ${minHours}h antes). Caso precise desmarcar, fale com a barbearia pelo WhatsApp.',
              style: TextStyle(
                fontSize: 12,
                height: 1.35,
                color: canCancel
                    ? Colors.blue.shade900
                    : Colors.orange.shade900,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRow(String label, String value, {Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 14)),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: valueColor ?? AppColors.darkNavy,
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }
}
