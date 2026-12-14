import 'package:flutter/material.dart';
import 'package:barber_flow/core/presentation/widgets/app_network_image.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/core/utils/external_launcher.dart';
import 'package:barber_flow/features/booking/domain/entities/booking_entity.dart';

class ActiveBookingTabContent extends StatelessWidget {
  final BookingEntity booking;
  final VoidCallback onCancel;
  final VoidCallback onReschedule;

  const ActiveBookingTabContent({
    super.key,
    required this.booking,
    required this.onCancel,
    required this.onReschedule,
  });

  static const _months = [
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

  static const _daysOfWeek = ['Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb', 'Dom'];

  @override
  Widget build(BuildContext context) {
    final date = booking.selectedDate!;
    final monthName = _months[date.month - 1];
    final dayOfWeek = _daysOfWeek[date.weekday - 1];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildBarbershopCard(context),
        const SizedBox(height: 24),
        _buildInfoSection(
          icon: Icons.calendar_month,
          title: 'Data & Horário',
          content:
              '$dayOfWeek, ${date.day} $monthName - ${booking.selectedTime} (${booking.formattedTotalDuration})',
        ),
        const SizedBox(height: 20),
        _buildInfoSection(
          icon: Icons.content_cut,
          title: booking.selectedServices.length > 1
              ? 'Serviços selecionados'
              : 'Serviço selecionado',
          image: booking.selectedService?.imageUrl,
          content: booking.servicesSummary,
          subcontent:
              'Total: R\$ ${booking.totalPrice.toStringAsFixed(2)} • ${booking.status.label}',
        ),
        const SizedBox(height: 20),
        if (booking.selectedBarber != null)
          _buildInfoSection(
            icon: Icons.person,
            title: 'Profissional',
            image: booking.selectedBarber!.imageUrl,
            content: booking.selectedBarber!.name,
            subcontent: booking.selectedBarber!.role,
          )
        else if (booking.anyBarber)
          _buildInfoSection(
            icon: Icons.person,
            title: 'Profissional',
            content: 'Primeiro profissional disponível',
          ),
        if (booking.notes != null && booking.notes!.isNotEmpty) ...[
          const SizedBox(height: 20),
          _buildInfoSection(
            icon: Icons.notes,
            title: 'Observações',
            content: booking.notes!,
          ),
        ],
      ],
    );
  }

  Widget _buildBarbershopCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: const Color(0xFFF3F4F6)),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: booking.barberShop.imageUrl.isNotEmpty
                    ? AppNetworkImage(
                        imageUrl: booking.barberShop.imageUrl,
                        width: 64,
                        height: 64,
                        fit: BoxFit.cover,
                        errorWidget: (context, url, error) => const Icon(
                          Icons.broken_image,
                          size: 64,
                          color: Colors.grey,
                        ),
                      )
                    : Container(
                        width: 64,
                        height: 64,
                        color: Colors.grey[200],
                        child: const Icon(
                          Icons.storefront,
                          size: 32,
                          color: AppColors.primaryOrange,
                        ),
                      ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      booking.barberShop.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF111827),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on,
                          size: 14,
                          color: Color(0xFF9CA3AF),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            '${booking.barberShop.address} (${booking.barberShop.distance})',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF9CA3AF),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.star,
                          size: 14,
                          color: Color(0xFF6B7280),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${booking.barberShop.rating.toStringAsFixed(1)} (${booking.barberShop.reviewsCount})',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: Color(0xFFE5E7EB), height: 1),
          const SizedBox(height: 14),
          Row(
            children: [
              _buildActionButton(
                Icons.place,
                'Maps',
                () {
                  ExternalLauncher.openMaps(
                    context,
                    address: booking.barberShop.address,
                    latitude: booking.barberShop.latitude,
                    longitude: booking.barberShop.longitude,
                  );
                },
                Colors.green,
                const Color(0xFF6B7280),
              ),
              const SizedBox(width: 20),
              _buildActionButton(
                Icons.chat,
                'WhatsApp',
                () {
                  final date = booking.selectedDate;
                  final dateLabel = date != null
                      ? '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}'
                      : '';
                  ExternalLauncher.openWhatsApp(
                    context,
                    phoneNumber: booking.barberShop.phoneNumber,
                    message:
                        'Olá! Tenho um agendamento na ${booking.barberShop.name} ($dateLabel às ${booking.selectedTime ?? ''}).',
                  );
                },
                const Color(0xFF25D366),
                const Color(0xFF6B7280),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SizedBox(
                  height: 42,
                  child: OutlinedButton(
                    onPressed: onReschedule,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.darkNavy,
                      side: const BorderSide(color: AppColors.darkNavy),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      minimumSize: const Size(0, 42),
                    ),
                    child: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        'Remarcar',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: SizedBox(
                  height: 42,
                  child: ElevatedButton(
                    onPressed: onCancel,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.darkNavy,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      minimumSize: const Size(0, 42),
                      elevation: 0,
                    ),
                    child: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        'Cancelar',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(
    IconData icon,
    String label,
    VoidCallback onTap,
    Color iconColor,
    Color textColor,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Icon(icon, color: iconColor, size: 24),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: textColor,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoSection({
    required IconData icon,
    required String title,
    String? image,
    required String content,
    String? subcontent,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: const Color(0xFF111827), size: 18),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF111827),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (image != null)
          Row(
            children: [
              ClipOval(
                child: image.isNotEmpty
                    ? AppNetworkImage(
                        imageUrl: image,
                        width: 48,
                        height: 48,
                        fit: BoxFit.cover,
                        errorWidget: (context, url, error) => const Icon(
                          Icons.broken_image,
                          size: 48,
                          color: Colors.grey,
                        ),
                      )
                    : Container(
                        width: 48,
                        height: 48,
                        color: Colors.grey[200],
                        child: Icon(
                          icon,
                          size: 24,
                          color: AppColors.primaryOrange,
                        ),
                      ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      content,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF111827),
                      ),
                    ),
                    if (subcontent != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        subcontent,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          )
        else
          Text(
            content,
            style: const TextStyle(fontSize: 15, color: Color(0xFF6B7280)),
          ),
      ],
    );
  }
}
