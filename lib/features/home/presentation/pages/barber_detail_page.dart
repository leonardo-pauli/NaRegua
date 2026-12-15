import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:barber_flow/core/presentation/widgets/app_refresh_indicator.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/core/presentation/widgets/custom_button.dart';
import 'package:barber_flow/features/home/domain/entities/barber_shop.dart';
import 'package:barber_flow/features/home/presentation/cubit/home_barbers_cubit.dart';
import 'package:barber_flow/features/booking/domain/entities/booking_entity.dart';
import 'package:barber_flow/features/home/presentation/widgets/barber_about_tab.dart';
import 'package:barber_flow/features/home/presentation/widgets/barber_detail_header.dart';
import 'package:barber_flow/features/home/presentation/widgets/barber_services_tab.dart';
import 'package:barber_flow/features/home/presentation/widgets/barber_schedule_tab.dart';

class BarberDetailArgs {
  final BarberShop barberShop;
  final String? heroTag;

  const BarberDetailArgs({required this.barberShop, this.heroTag});
}

class BarberDetailPage extends StatefulWidget {
  final BarberShop barberShop;
  final String? heroTag;

  const BarberDetailPage({
    super.key,
    required this.barberShop,
    this.heroTag,
  });

  @override
  State<BarberDetailPage> createState() => _BarberDetailPageState();
}

class _BarberDetailPageState extends State<BarberDetailPage> {
  int _selectedTabIndex = 0;
  String? _selectedTimeSlot;
  DateTime _selectedDate = DateTime.now();

  BarberShop _resolveShop(BuildContext context) {
    try {
      final state = context.watch<HomeBarbersCubit>().state;
      if (state is HomeBarbersLoaded) {
        for (final shop in state.shops) {
          if (shop.id == widget.barberShop.id) return shop;
        }
      }
    } catch (_) {
      // HomeBarbersCubit may not be provided in isolated widget tests.
    }
    return widget.barberShop;
  }

  Future<void> _onRefresh() async {
    try {
      await context.read<HomeBarbersCubit>().refresh();
    } catch (_) {
      // Isolated test fallback.
    }
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentShop = _resolveShop(context);
    final palette = context.palette;

    return Scaffold(
      backgroundColor: palette.scaffold,
      appBar: AppBar(
        backgroundColor: palette.surface,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: palette.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Detalhes da Barbearia',
          style: TextStyle(
            color: palette.textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: false,
      ),
      body: Stack(
        children: [
          AppRefreshIndicator(
            onRefresh: _onRefresh,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(left: 24, right: 24, bottom: 112),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  BarberDetailHeader(
                    barberShop: currentShop,
                    heroTag: widget.heroTag,
                  ),
                  const SizedBox(height: 24),
                  _buildTabs(),
                  const SizedBox(height: 24),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    child: KeyedSubtree(
                      key: ValueKey(_selectedTabIndex),
                      child: _buildTabContent(currentShop),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              decoration: BoxDecoration(
                color: palette.surface,
                border: Border(top: BorderSide(color: palette.border)),
                boxShadow: [
                  if (!context.isDarkMode)
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 12,
                      offset: const Offset(0, -4),
                    ),
                ],
              ),
              child: CustomButton(
                text: 'Agendar Agora',
                onPressed: () {
                  final booking = BookingEntity(
                    barberShop: currentShop,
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
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: palette.surfaceElevated,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: palette.border),
      ),
      child: Row(
        children: [
          Expanded(child: _buildTabItem(0, Icons.info_outline, 'Sobre')),
          _buildTabSeparator(),
          Expanded(child: _buildTabItem(1, Icons.content_cut, 'Serviços')),
          _buildTabSeparator(),
          Expanded(child: _buildTabItem(2, Icons.calendar_month, 'Horários')),
        ],
      ),
    );
  }

  Widget _buildTabSeparator() {
    return Container(
      height: 20,
      width: 1,
      color: context.palette.border,
      margin: const EdgeInsets.symmetric(horizontal: 4),
    );
  }

  Widget _buildTabItem(int index, IconData icon, String label) {
    final isSelected = _selectedTabIndex == index;
    final palette = context.palette;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      decoration: BoxDecoration(
        color: isSelected ? palette.surface : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        border: isSelected
            ? Border.all(color: palette.brandOrange.withValues(alpha: 0.45))
            : null,
        boxShadow: isSelected && !context.isDarkMode
            ? [
                BoxShadow(
                  color: palette.cardShadow,
                  blurRadius: 6,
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
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 16,
                  color: isSelected
                      ? palette.brandOrange
                      : palette.textSecondary,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: isSelected
                          ? palette.textPrimary
                          : palette.textSecondary,
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.w500,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTabContent(BarberShop shop) {
    switch (_selectedTabIndex) {
      case 1:
        return BarberServicesTab(barberShop: shop);
      case 2:
        return BarberScheduleTab(
          barberShop: shop,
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
      case 0:
      default:
        return BarberAboutTab(barberShop: shop);
    }
  }
}
