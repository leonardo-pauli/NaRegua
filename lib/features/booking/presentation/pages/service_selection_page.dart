import 'package:flutter/material.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/features/booking/domain/entities/booking_entity.dart';
import 'package:barber_flow/features/home/domain/entities/barber_service.dart';
import 'package:cached_network_image/cached_network_image.dart';

class ServiceSelectionPage extends StatefulWidget {
  final BookingEntity booking;

  const ServiceSelectionPage({super.key, required this.booking});

  @override
  State<ServiceSelectionPage> createState() => _ServiceSelectionPageState();
}

class _ServiceSelectionPageState extends State<ServiceSelectionPage> {
  BarberService? _selectedService;

  void _onNext() {
    if (_selectedService == null) return;

    widget.booking.selectedService = _selectedService;

    // Se for barbeiro solo, pula a tela de escolha de barbeiro
    if (widget.booking.barberShop.isSoloBarber) {
      Navigator.pushNamed(
        context,
        '/booking_date_time',
        arguments: widget.booking,
      );
    } else {
      Navigator.pushNamed(
        context,
        '/booking_barber',
        arguments: widget.booking,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final services = widget.booking.barberShop.services;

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
          'Escolha o Serviço',
          style: TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(24),
              itemCount: services.length,
              itemBuilder: (context, index) {
                final service = services[index];
                final isSelected = _selectedService?.id == service.id;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Material(
                    color: isSelected
                        ? AppColors.darkNavy.withValues(alpha: 0.05)
                        : Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(
                        color: isSelected
                            ? AppColors.darkNavy
                            : Colors.grey[200]!,
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          _selectedService = service;
                        });
                      },
                      borderRadius: BorderRadius.circular(16),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 28,
                              backgroundColor: AppColors.scaffoldBg,
                              backgroundImage: service.imageUrl.isNotEmpty
                                  ? CachedNetworkImageProvider(
                                      service.imageUrl,
                                    )
                                  : null,
                              onBackgroundImageError: (_, _) => {},
                              child: service.imageUrl.isEmpty
                                  ? const Icon(
                                      Icons.cut,
                                      color: AppColors.primaryOrange,
                                    )
                                  : null,
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    service.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      color: AppColors.darkNavy,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    service.description,
                                    style: TextStyle(
                                      color: Colors.grey[500],
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  'R\$ ${service.price.toInt()}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: AppColors.darkNavy,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Icon(
                                  isSelected
                                      ? Icons.radio_button_checked
                                      : Icons.radio_button_unchecked,
                                  color: isSelected
                                      ? AppColors.darkNavy
                                      : Colors.grey[400],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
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
            child: SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _selectedService == null ? null : _onNext,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.darkNavy,
                  disabledBackgroundColor: Colors.grey[300],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text(
                  'Continuar',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
