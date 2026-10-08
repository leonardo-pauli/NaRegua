import 'package:flutter/material.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/core/presentation/widgets/custom_button.dart';
import 'package:barber_flow/features/home/domain/entities/barber_shop.dart';
import 'package:barber_flow/features/booking/domain/entities/booking_entity.dart';

import 'package:barber_flow/features/home/presentation/widgets/barber_about_tab.dart';
import 'package:barber_flow/features/home/presentation/widgets/barber_services_tab.dart';
import 'package:barber_flow/features/home/presentation/widgets/barber_schedule_tab.dart';
import 'package:barber_flow/features/home/presentation/widgets/barber_review_tab.dart';
import 'package:cached_network_image/cached_network_image.dart';

class BarberDetailPage extends StatefulWidget {
  final BarberShop barberShop;

  const BarberDetailPage({super.key, required this.barberShop});

  @override
  State<BarberDetailPage> createState() => _BarberDetailPageState();
}

class _BarberDetailPageState extends State<BarberDetailPage> {
  int _selectedTabIndex = 0;
  String? _selectedTimeSlot;
  DateTime _selectedDate = DateTime.now();

  @override
  Widget build(BuildContext context) {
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
          'Detalhes da Barbearia',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: false,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.only(left: 24, right: 24, bottom: 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                _buildCoverImage(),
                const SizedBox(height: 16),
                _buildTitleAndInfo(),
                const SizedBox(height: 24),
                _buildActionButtons(),
                const SizedBox(height: 24),
                _buildTabs(),
                const SizedBox(height: 24),
                _buildTabContent(),
              ],
            ),
          ),
          // Fixed Bottom Button
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: CustomButton(
                text: 'Agendar Agora',
                onPressed: () {
                  final booking = BookingEntity(
                    barberShop: widget.barberShop,
                    selectedDate: _selectedDate,
                    selectedTime: _selectedTimeSlot ?? '00:00',
                  );
                  Navigator.pushNamed(
                    context,
                    '/booking_service',
                    arguments: booking,
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCoverImage() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Stack(
        children: [
          CachedNetworkImage(
            imageUrl: widget.barberShop.imageUrl,
            height: 220,
            width: double.infinity,
            fit: BoxFit.cover,
            errorWidget: (context, url, error) {
              return Container(
                height: 220,
                width: double.infinity,
                color: Colors.grey[200],
                child: const Icon(Icons.broken_image, color: Colors.grey),
              );
            },
          ),
          Positioned(
            top: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: widget.barberShop.isOpen
                    ? const Color(0xFF10B981)
                    : Colors.red,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                widget.barberShop.isOpen ? 'Aberto' : 'Fechado',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTitleAndInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${widget.barberShop.name} - ${widget.barberShop.subtitle}',
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFF111827),
            height: 1.3,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Icon(Icons.location_on, size: 16, color: Colors.grey[400]),
            const SizedBox(width: 4),
            Text(
              '${widget.barberShop.address} (${widget.barberShop.distance})',
              style: TextStyle(fontSize: 14, color: Colors.grey[500]),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Icon(Icons.star, color: Colors.grey[400], size: 16),
            const SizedBox(width: 4),
            Text(
              widget.barberShop.rating.toStringAsFixed(1),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.grey[500],
              ),
            ),
            const SizedBox(width: 4),
            Text(
              '(${widget.barberShop.reviewsCount})',
              style: TextStyle(fontSize: 14, color: Colors.grey[400]),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildActionButton(Icons.place, 'Mapa', Colors.blue),
        _buildActionButton(Icons.chat, 'WhatsApp', const Color(0xFF25D366)),
        _buildActionButton(Icons.share, 'Compartilhar', AppColors.darkNavy),
        _buildActionButton(Icons.favorite, 'Favorito', Colors.red),
      ],
    );
  }

  Widget _buildActionButton(IconData icon, String label, Color iconColor) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          // TODO: Implementar ação
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: iconColor, size: 24),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabs() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.darkNavy.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ShaderMask(
        shaderCallback: (Rect bounds) {
          return const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [Colors.black, Colors.black, Colors.transparent],
            stops: [0.0, 0.85, 1.0],
          ).createShader(bounds);
        },
        blendMode: BlendMode.dstIn,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildTabItem(0, Icons.info_outline, 'Sobre'),
              _buildTabSeparator(),
              _buildTabItem(1, Icons.content_cut, 'Serviços'),
              _buildTabSeparator(),
              _buildTabItem(2, Icons.calendar_month, 'Horários'),
              _buildTabSeparator(),
              _buildTabItem(3, Icons.star_outline, 'Avaliações'),
              const SizedBox(width: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabSeparator() {
    return Container(
      height: 20,
      width: 1,
      color: Colors.grey[300],
      margin: const EdgeInsets.symmetric(horizontal: 4),
    );
  }

  Widget _buildTabItem(int index, IconData icon, String label) {
    final isSelected = _selectedTabIndex == index;
    return Container(
      decoration: BoxDecoration(
        color: isSelected ? Colors.white : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        border: isSelected
            ? Border.all(color: AppColors.darkNavy.withValues(alpha: 0.2))
            : null,
        boxShadow: isSelected
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            setState(() {
              _selectedTabIndex = index;
            });
          },
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 16,
                  color: isSelected ? AppColors.darkNavy : Colors.grey[500],
                ),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: TextStyle(
                    color: isSelected ? AppColors.darkNavy : Colors.grey[500],
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTabContent() {
    switch (_selectedTabIndex) {
      case 1:
        return BarberServicesTab(barberShop: widget.barberShop);
      case 2:
        return BarberScheduleTab(
          barberShop: widget.barberShop,
          selectedDate: _selectedDate,
          selectedTimeSlot: _selectedTimeSlot,
          onDateChanged: (date) {
            setState(() {
              _selectedDate = date;
              _selectedTimeSlot = null;
            });
          },
          onTimeSlotChanged: (time) {
            setState(() {
              _selectedTimeSlot = time;
            });
          },
        );
      case 3:
        return BarberReviewTab(barberShop: widget.barberShop);
      case 0:
      default:
        return BarberAboutTab(barberShop: widget.barberShop);
    }
  }
}
