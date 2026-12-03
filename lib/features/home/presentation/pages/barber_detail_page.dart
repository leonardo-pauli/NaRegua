import 'package:flutter/material.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/core/presentation/widgets/custom_button.dart';
import 'package:barber_flow/features/home/domain/entities/barber_shop.dart';
import 'package:barber_flow/features/booking/domain/entities/booking_entity.dart';
import 'package:barber_flow/features/home/presentation/widgets/barber_about_tab.dart';
import 'package:barber_flow/features/home/presentation/widgets/barber_detail_header.dart';
import 'package:barber_flow/features/home/presentation/widgets/barber_services_tab.dart';
import 'package:barber_flow/features/home/presentation/widgets/barber_schedule_tab.dart';
import 'package:barber_flow/features/home/presentation/widgets/barber_review_tab.dart';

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
                BarberDetailHeader(barberShop: widget.barberShop),
                const SizedBox(height: 24),
                _buildTabs(),
                const SizedBox(height: 24),
                _buildTabContent(),
              ],
            ),
          ),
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
                    selectedDate: _selectedTimeSlot != null
                        ? _selectedDate
                        : null,
                    selectedTime: _selectedTimeSlot,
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
