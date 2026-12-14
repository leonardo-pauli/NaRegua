import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:barber_flow/core/presentation/widgets/app_network_image.dart';
import 'package:barber_flow/core/presentation/widgets/app_refresh_indicator.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/features/booking/domain/entities/booking_entity.dart';
import 'package:barber_flow/features/home/domain/entities/barber_service.dart';
import 'package:barber_flow/features/home/domain/entities/barber_shop.dart';
import 'package:barber_flow/features/home/presentation/cubit/home_barbers_cubit.dart';

class ServiceSelectionPage extends StatefulWidget {
  final BookingEntity booking;

  const ServiceSelectionPage({super.key, required this.booking});

  @override
  State<ServiceSelectionPage> createState() => _ServiceSelectionPageState();
}

class _ServiceSelectionPageState extends State<ServiceSelectionPage> {
  late final List<BarberService> _selectedServices;

  @override
  void initState() {
    super.initState();
    _selectedServices = List<BarberService>.from(
      widget.booking.selectedServices,
    );
  }

  void _toggleService(BarberService service) {
    setState(() {
      final exists = _selectedServices.any((s) => s.id == service.id);
      if (exists) {
        _selectedServices.removeWhere((s) => s.id == service.id);
      } else {
        _selectedServices.add(service);
      }
    });
  }

  double get _totalPrice =>
      _selectedServices.fold(0.0, (sum, s) => sum + s.price);

  int get _totalDuration =>
      _selectedServices.fold(0, (sum, s) => sum + s.durationMinutes);

  String get _formattedDuration {
    final total = _totalDuration;
    if (total < 60) return '$total min';
    final hours = total ~/ 60;
    final mins = total % 60;
    return mins == 0 ? '${hours}h' : '${hours}h ${mins}min';
  }

  void _onNext() {
    if (_selectedServices.isEmpty) return;

    widget.booking.selectedServices = List<BarberService>.from(
      _selectedServices,
    );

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

  BarberShop _resolveShop(BuildContext context) {
    try {
      final state = context.watch<HomeBarbersCubit>().state;
      if (state is HomeBarbersLoaded) {
        for (final shop in state.shops) {
          if (shop.id == widget.booking.barberShop.id) return shop;
        }
      }
    } catch (_) {
      // HomeBarbersCubit may not be provided in isolated widget tests.
    }
    return widget.booking.barberShop;
  }

  Future<void> _onRefresh() async {
    try {
      await context.read<HomeBarbersCubit>().refresh();
    } catch (_) {
      // Isolated test fallback.
    }
  }

  @override
  Widget build(BuildContext context) {
    final shop = _resolveShop(context);
    final services = shop.services;
    final totalSteps = shop.isSoloBarber ? 3 : 4;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          children: [
            const Text(
              'Escolha os Serviços',
              style: TextStyle(
                color: Colors.black,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Passo 1 de $totalSteps • Selecione um ou mais',
              style: TextStyle(
                color: Colors.grey[500],
                fontSize: 12,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: AppRefreshIndicator(
              onRefresh: _onRefresh,
              child: ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(24),
                itemCount: services.length,
              itemBuilder: (context, index) {
                final service = services[index];
                final isSelected = _selectedServices.any(
                  (s) => s.id == service.id,
                );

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
                      onTap: () => _toggleService(service),
                      borderRadius: BorderRadius.circular(16),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 28,
                              backgroundColor: AppColors.scaffoldBg,
                              backgroundImage: AppImageHelper.imageProvider(
                                service.imageUrl,
                              ),
                              onBackgroundImageError:
                                  AppImageHelper.imageProvider(
                                            service.imageUrl,
                                          ) !=
                                          null
                                      ? (_, _) {}
                                      : null,
                              child: AppImageHelper.imageProvider(
                                        service.imageUrl,
                                      ) ==
                                      null
                                  ? const Icon(
                                      Icons.content_cut_rounded,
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
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.schedule,
                                        size: 14,
                                        color: Colors.grey[500],
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        service.formattedDuration,
                                        style: TextStyle(
                                          color: Colors.grey[600],
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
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
                                      ? Icons.check_box
                                      : Icons.check_box_outline_blank,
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
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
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
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_selectedServices.isNotEmpty) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${_selectedServices.length} ${_selectedServices.length == 1 ? 'serviço' : 'serviços'} • $_formattedDuration',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: Colors.grey[600],
                        ),
                      ),
                      Text(
                        'R\$ ${_totalPrice.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.darkNavy,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                ],
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _selectedServices.isEmpty ? null : _onNext,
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
              ],
            ),
          ),
        ],
      ),
    );
  }
}
