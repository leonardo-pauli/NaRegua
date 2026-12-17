import 'package:flutter/material.dart';
import 'package:barber_flow/core/platform/app_haptics.dart';
import 'package:barber_flow/core/presentation/responsive/responsive_layout.dart';
import 'package:barber_flow/core/presentation/widgets/web_client_navbar.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:barber_flow/core/presentation/widgets/app_animations.dart';
import 'package:barber_flow/core/presentation/widgets/creative_ui_widgets.dart';
import 'package:barber_flow/core/presentation/widgets/app_network_image.dart';
import 'package:barber_flow/core/presentation/widgets/app_refresh_indicator.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/core/theme/app_spacing.dart';
import 'package:barber_flow/core/theme/app_theme.dart';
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

    final updatedBooking = widget.booking.copyWith(
      selectedServices: _selectedServices,
    );

    if (updatedBooking.barberShop.isSoloBarber) {
      Navigator.pushNamed(
        context,
        '/booking_date_time',
        arguments: updatedBooking,
      );
    } else {
      Navigator.pushNamed(
        context,
        '/booking_barber',
        arguments: updatedBooking,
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
    final palette = context.palette;
    final shop = _resolveShop(context);
    final services = shop.services;
    final totalSteps = shop.isSoloBarber ? 3 : 4;

    return Scaffold(
      backgroundColor: palette.scaffold,
      appBar: ResponsiveLayout.isDesktopWeb(context)
          ? WebDesktopPageBar(
              title: 'Escolha os Serviços · Passo 1 de $totalSteps',
              backLabel: 'Barbearia',
            )
          : AppBar(
              backgroundColor: palette.scaffold,
              elevation: 0,
              leading: IconButton(
                icon: Icon(Icons.arrow_back, color: palette.textPrimary),
                onPressed: () => Navigator.pop(context),
              ),
              title: Column(
                children: [
                  Text(
                    'Escolha os Serviços',
                    style: AppTheme.displayStyle(
                      color: palette.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    'Passo 1 de $totalSteps • Selecione um ou mais',
                    style: TextStyle(
                      color: palette.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                ],
              ),
              centerTitle: true,
            ),
      body: WebContentContainer(
        maxWidth: ResponsiveLayout.maxFormWidth,
        child: Column(
          children: [
            RulerProgressBar(currentStep: 1, totalSteps: totalSteps),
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

                    return FadeSlideIn(
                      delay: Duration(milliseconds: (index.clamp(0, 6)) * 35),
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          curve: Curves.easeOutCubic,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? palette.brandOrange.withValues(alpha: 0.08)
                                : palette.surface,
                            borderRadius: AppRadius.control,
                            border: Border.all(
                              color: isSelected
                                  ? palette.brandOrange
                                  : palette.border,
                              width: isSelected ? 1.6 : 1,
                            ),
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () {
                                AppHaptics.selectionClick();
                                _toggleService(service);
                              },
                              borderRadius: AppRadius.control,
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 52,
                                      height: 52,
                                      decoration: BoxDecoration(
                                        color: palette.surfaceElevated,
                                        borderRadius: AppRadius.chip,
                                        border: Border.all(
                                          color: palette.border,
                                        ),
                                      ),
                                      clipBehavior: Clip.antiAlias,
                                      child:
                                          AppImageHelper.imageProvider(
                                                service.imageUrl,
                                              ) !=
                                              null
                                          ? Image(
                                              image:
                                                  AppImageHelper.imageProvider(
                                                    service.imageUrl,
                                                  )!,
                                              fit: BoxFit.cover,
                                              errorBuilder: (_, _, _) =>
                                                  const Icon(
                                                    Icons.content_cut_rounded,
                                                    color:
                                                        AppColors.primaryOrange,
                                                    size: 20,
                                                  ),
                                            )
                                          : const Icon(
                                              Icons.content_cut_rounded,
                                              color: AppColors.primaryOrange,
                                              size: 20,
                                            ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            service.name,
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                              color: palette.textPrimary,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            service.description,
                                            style: TextStyle(
                                              color: palette.textSecondary,
                                              fontSize: 13,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Row(
                                            children: [
                                              Icon(
                                                Icons.schedule,
                                                size: 14,
                                                color: palette.textMuted,
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                service.formattedDuration,
                                                style: TextStyle(
                                                  color: palette.textSecondary,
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
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          'R\$ ${service.price.toInt()}',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                            color: palette.brandOrange,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        AnimatedSwitcher(
                                          duration: const Duration(
                                            milliseconds: 180,
                                          ),
                                          transitionBuilder: (child, anim) =>
                                              ScaleTransition(
                                                scale: anim,
                                                child: FadeTransition(
                                                  opacity: anim,
                                                  child: child,
                                                ),
                                              ),
                                          child: Icon(
                                            isSelected
                                                ? Icons.check_box
                                                : Icons.check_box_outline_blank,
                                            key: ValueKey<bool>(isSelected),
                                            color: isSelected
                                                ? palette.brandOrange
                                                : palette.textMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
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
                color: palette.surface,
                border: Border(top: BorderSide(color: palette.border)),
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
                            color: palette.textSecondary,
                          ),
                        ),
                        Text(
                          'R\$ ${_totalPrice.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: palette.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _selectedServices.isEmpty ? null : _onNext,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryOrange,
                        disabledBackgroundColor: palette.border,
                        shape: const RoundedRectangleBorder(
                          borderRadius: AppRadius.control,
                        ),
                      ),
                      child: const Text(
                        'Continuar',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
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
      ),
    );
  }
}
