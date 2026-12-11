import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/core/utils/external_launcher.dart';
import 'package:barber_flow/features/barber/domain/entities/appointment_entity.dart';
import 'package:barber_flow/features/booking/domain/entities/booking_entity.dart';
import 'package:flutter/material.dart';

class AppointmentCard extends StatelessWidget {
  final AppointmentEntity appointment;
  final bool isUpdating;
  final ValueChanged<BookingStatus> onStatusChange;
  final VoidCallback? onReschedule;

  const AppointmentCard({
    super.key,
    required this.appointment,
    required this.isUpdating,
    required this.onStatusChange,
    this.onReschedule,
  });

  Color _statusColor(BookingStatus status) {
    return switch (status) {
      BookingStatus.pending => Colors.orange.shade700,
      BookingStatus.confirmed => Colors.blue.shade700,
      BookingStatus.inProgress => Colors.purple.shade700,
      BookingStatus.completed => Colors.green.shade700,
      BookingStatus.cancelled => Colors.red.shade700,
      BookingStatus.noShow => Colors.brown.shade700,
    };
  }

  Future<void> _confirmNoShow(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Marcar como não compareceu?'),
        content: Text(
          'Deseja registrar que ${appointment.clientName} não compareceu ao horário de ${appointment.scheduledTime}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Voltar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.brown.shade700),
            child: const Text('Marcar No-show'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      onStatusChange(BookingStatus.noShow);
    }
  }

  Future<void> _confirmCancel(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancelar agendamento?'),
        content: Text(
          'Deseja cancelar o atendimento de ${appointment.clientName} às ${appointment.scheduledTime}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Voltar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red.shade700),
            child: const Text('Cancelar agendamento'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      onStatusChange(BookingStatus.cancelled);
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor(appointment.status);
    final nextStatus = appointment.nextStatus;
    final nextLabel = appointment.nextActionLabel;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.darkNavy,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.access_time_rounded,
                      size: 14,
                      color: AppColors.primaryOrange,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      appointment.scheduledTime,
                      style: const TextStyle(
                        color: AppColors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                appointment.formattedDate,
                style: const TextStyle(
                  color: AppColors.textGray,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  appointment.status.label,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      appointment.clientName,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkNavy,
                      ),
                    ),
                    if (appointment.clientPhone.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        appointment.clientPhone,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textGray,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (appointment.clientPhone.isNotEmpty)
                IconButton(
                  onPressed: () {
                    ExternalLauncher.openWhatsApp(
                      context,
                      phoneNumber: appointment.clientPhone,
                      message:
                          'Olá ${appointment.clientName}! Sobre seu agendamento na ${appointment.barberShopName} (${appointment.formattedDate} às ${appointment.scheduledTime}).',
                    );
                  },
                  icon: const Icon(
                    Icons.chat_rounded,
                    color: Color(0xFF25D366),
                  ),
                  tooltip: 'Falar no WhatsApp',
                ),
              if (appointment.isActive && onReschedule != null)
                IconButton(
                  onPressed: isUpdating ? null : onReschedule,
                  icon: const Icon(
                    Icons.edit_calendar_rounded,
                    color: AppColors.darkNavy,
                  ),
                  tooltip: 'Remarcar horário',
                ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(
                Icons.content_cut_rounded,
                size: 16,
                color: AppColors.primaryOrange,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  appointment.servicesSummary.isEmpty
                      ? 'Serviço agendado'
                      : appointment.servicesSummary,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Text(
                appointment.formattedPrice,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkNavy,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '• ${appointment.formattedDuration}',
                style: const TextStyle(fontSize: 13, color: AppColors.textGray),
              ),
              if (appointment.professionalName.isNotEmpty) ...[
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '• ${appointment.professionalName}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textGray,
                    ),
                  ),
                ),
              ],
            ],
          ),
          if (appointment.notes.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.inputFill,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                'Obs: ${appointment.notes}',
                style: const TextStyle(fontSize: 12, color: AppColors.textDark),
              ),
            ),
          ],
          if (nextStatus != null && nextLabel != null) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: isUpdating
                          ? null
                          : () => onStatusChange(nextStatus),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.darkNavy,
                        foregroundColor: AppColors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: isUpdating
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.white,
                              ),
                            )
                          : Text(
                              nextLabel,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                    ),
                  ),
                ),
                if (appointment.canCancel) ...[
                  const SizedBox(width: 10),
                  SizedBox(
                    height: 48,
                    child: OutlinedButton(
                      onPressed: isUpdating
                          ? null
                          : () => _confirmCancel(context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red.shade700,
                        side: BorderSide(color: Colors.red.shade300),
                        minimumSize: const Size(0, 48),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Cancelar',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ],
            ),
            if (appointment.status == BookingStatus.confirmed ||
                appointment.status == BookingStatus.inProgress) ...[
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed:
                      isUpdating ? null : () => _confirmNoShow(context),
                  icon: Icon(
                    Icons.person_off_outlined,
                    size: 16,
                    color: Colors.brown.shade700,
                  ),
                  label: Text(
                    'Não compareceu (No-show)',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.brown.shade700,
                    ),
                  ),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    minimumSize: const Size(0, 32),
                  ),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}
