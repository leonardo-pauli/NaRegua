import 'package:flutter/material.dart';
import 'package:barber_flow/core/di/injection_container.dart';
import 'package:barber_flow/core/services/notification_service.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/core/utils/external_launcher.dart';
import 'package:barber_flow/features/barber/domain/usecases/update_appointment_status.dart';
import 'package:barber_flow/features/booking/domain/entities/booking_entity.dart';
import 'package:barber_flow/features/booking/presentation/state/booking_state.dart';
import 'package:cached_network_image/cached_network_image.dart';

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

  @override
  Widget build(BuildContext context) {
    final date = booking.selectedDate!;
    final time = booking.selectedTime!;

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
      body: SingleChildScrollView(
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
                    backgroundImage: booking.barberShop.imageUrl.isNotEmpty
                        ? CachedNetworkImageProvider(
                            booking.barberShop.imageUrl,
                          )
                        : null,
                    onBackgroundImageError: (_, _) => {},
                    child: booking.barberShop.imageUrl.isEmpty
                        ? const Icon(
                            Icons.storefront,
                            size: 40,
                            color: AppColors.primaryOrange,
                          )
                        : null,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    booking.barberShop.name,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkNavy,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    booking.barberShop.address,
                    style: TextStyle(fontSize: 14, color: Colors.grey[600]),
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
                              address: booking.barberShop.address,
                              latitude: booking.barberShop.latitude,
                              longitude: booking.barberShop.longitude,
                            );
                          },
                          icon: const Icon(Icons.place, color: Colors.blue),
                          label: const Text('Abrir Mapa'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.darkNavy,
                            side: BorderSide(color: Colors.grey[300]!),
                            padding: const EdgeInsets.symmetric(vertical: 12),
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
                              phoneNumber: booking.barberShop.phoneNumber,
                              message:
                                  'Olá! Tenho um agendamento na ${booking.barberShop.name} (${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')} às $time).',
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
                            padding: const EdgeInsets.symmetric(vertical: 12),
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
                    booking.selectedServices.length > 1
                        ? 'Serviços'
                        : 'Serviço',
                    booking.servicesSummary,
                  ),
                  const Divider(height: 24),
                  _buildRow('Duração', booking.formattedTotalDuration),
                  if (!booking.barberShop.isSoloBarber) ...[
                    const Divider(height: 24),
                    _buildRow('Profissional', booking.professionalLabel),
                  ],
                  const Divider(height: 24),
                  _buildRow(
                    'Data',
                    '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}',
                  ),
                  const Divider(height: 24),
                  _buildRow('Horário', time),
                  if (booking.notes != null && booking.notes!.isNotEmpty) ...[
                    const Divider(height: 24),
                    _buildRow('Observações', booking.notes!),
                  ],
                  const Divider(height: 24),
                  _buildRow(
                    'Status',
                    booking.status.label,
                    valueColor: booking.status == BookingStatus.cancelled
                        ? Colors.red
                        : Colors.green,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            if (booking.isActive) ...[
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pushNamed(
                      context,
                      '/booking_reschedule',
                      arguments: booking,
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
                  onPressed: () => _onCancel(context),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.red),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'Cancelar Agendamento',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.red,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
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
