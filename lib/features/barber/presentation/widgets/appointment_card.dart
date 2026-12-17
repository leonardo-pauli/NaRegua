import 'package:barber_flow/core/presentation/widgets/app_icons.dart';
import 'package:barber_flow/core/presentation/widgets/na_regua_ui.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/core/theme/app_spacing.dart';
import 'package:barber_flow/core/theme/app_theme.dart';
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

  Color _statusColor(BookingStatus status, bool isDark) {
    return switch (status) {
      BookingStatus.pending => AppColors.primaryOrange,
      BookingStatus.confirmed =>
        isDark ? AppColors.orangeLight : AppColors.darkNavy,
      BookingStatus.inProgress => AppColors.navyLight,
      BookingStatus.completed => AppColors.success,
      BookingStatus.cancelled => AppColors.error,
      BookingStatus.noShow => AppColors.warning,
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
    final palette = context.palette;
    final isDark = context.isDarkMode;
    final isOverduePending = appointment.isOverduePending();
    final statusColor = isOverduePending
        ? AppColors.error
        : _statusColor(appointment.status, isDark);
    final nextStatus = appointment.nextStatus;
    final nextLabel = appointment.nextActionLabel;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: AppRadius.card,
        border: Border.all(
          color: isOverduePending
              ? AppColors.error.withValues(alpha: 0.6)
              : palette.border,
          width: isOverduePending ? 1.4 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 4, color: statusColor),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.darkNavy,
                            borderRadius: AppRadius.tag,
                          ),
                          child: Text(
                            appointment.scheduledTime,
                            style: AppTheme.displayStyle(
                              color: AppColors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 13.5,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          appointment.formattedDate,
                          style: TextStyle(
                            color: palette.textSecondary,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: NaReguaStatusTag(
                              label: appointment.statusLabel(),
                              color: statusColor,
                            ),
                          ),
                        ),
                      ],
                    ),
          if (isOverduePending) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.redAccent.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: Colors.redAccent.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.warning_amber_rounded,
                    size: 16,
                    color: Colors.redAccent,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'O horário passou sem confirmação. Confirme o atendimento ou cancele.',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: context.isDarkMode
                            ? Colors.red.shade200
                            : Colors.red.shade800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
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
                      style: AppTheme.displayStyle(
                        fontSize: 17.5,
                        fontWeight: FontWeight.w700,
                        color: palette.textPrimary,
                      ),
                    ),
                    if (appointment.clientPhone.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        appointment.clientPhone,
                        style: TextStyle(
                          fontSize: 13,
                          color: palette.textSecondary,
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
                  icon: AppIcons.whatsapp(size: 24),
                  tooltip: 'Falar no WhatsApp',
                ),
              if (appointment.isActive && onReschedule != null)
                IconButton(
                  onPressed: isUpdating ? null : onReschedule,
                  icon: Icon(
                    Icons.edit_calendar_rounded,
                    color: palette.brandPurple,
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
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: palette.textPrimary,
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
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: palette.brandOrange,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '• ${appointment.formattedDuration}',
                style: TextStyle(fontSize: 13, color: palette.textSecondary),
              ),
              if (appointment.professionalName.isNotEmpty) ...[
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '• ${appointment.professionalName}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      color: palette.textSecondary,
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
                color: palette.surfaceElevated,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                'Obs: ${appointment.notes}',
                style: TextStyle(fontSize: 12, color: palette.textPrimary),
              ),
            ),
          ],
          if (nextStatus != null && nextLabel != null ||
              appointment.canCancel) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                if (nextStatus != null && nextLabel != null)
                  Expanded(
                    child: SizedBox(
                      height: 44,
                      child: ElevatedButton(
                        onPressed: isUpdating
                            ? null
                            : () => onStatusChange(nextStatus),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryOrange,
                          foregroundColor: AppColors.white,
                          minimumSize: const Size(0, 44),
                          shape: const RoundedRectangleBorder(
                            borderRadius: AppRadius.control,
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
                  )
                else if (appointment.status == BookingStatus.confirmed)
                  Expanded(
                    child: Container(
                      height: 48,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: palette.surfaceElevated,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: palette.border),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.auto_mode_rounded,
                            size: 16,
                            color: palette.brandPurple,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Inicia às ${appointment.scheduledTime}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: palette.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                if (appointment.canCancel) ...[
                  if (nextStatus != null && nextLabel != null ||
                      appointment.status == BookingStatus.confirmed)
                    const SizedBox(width: 10),
                  SizedBox(
                    height: 44,
                    child: OutlinedButton(
                      onPressed: isUpdating
                          ? null
                          : () => _confirmCancel(context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.error,
                        side: BorderSide(
                          color: AppColors.error.withValues(alpha: 0.5),
                        ),
                        minimumSize: const Size(0, 44),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        shape: const RoundedRectangleBorder(
                          borderRadius: AppRadius.control,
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
                    color: Colors.amber.shade700,
                  ),
                  label: Text(
                    'Não compareceu (No-show)',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.amber.shade700,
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
              ),
            ),
          ],
        ),
      ),
    );
  }
}
