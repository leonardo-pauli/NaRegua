import 'package:flutter/material.dart';
import 'package:barber_flow/core/platform/app_haptics.dart';
import 'package:barber_flow/core/presentation/responsive/responsive_layout.dart';
import 'package:barber_flow/core/presentation/widgets/web_client_navbar.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:barber_flow/core/presentation/widgets/app_network_image.dart';
import 'package:barber_flow/core/presentation/widgets/creative_ui_widgets.dart';
import 'package:barber_flow/core/presentation/widgets/app_refresh_indicator.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/core/theme/app_spacing.dart';
import 'package:barber_flow/core/theme/app_theme.dart';
import 'package:barber_flow/features/booking/domain/entities/booking_entity.dart';
import 'package:barber_flow/features/home/domain/entities/barber_shop.dart';
import 'package:barber_flow/features/home/domain/entities/team_member.dart';
import 'package:barber_flow/features/home/presentation/cubit/home_barbers_cubit.dart';

class BarberSelectionPage extends StatefulWidget {
  final BookingEntity booking;

  const BarberSelectionPage({super.key, required this.booking});

  @override
  State<BarberSelectionPage> createState() => _BarberSelectionPageState();
}

class _BarberSelectionPageState extends State<BarberSelectionPage> {
  TeamMember? _selectedBarber;
  bool _anyBarber = false;

  @override
  void initState() {
    super.initState();
    _selectedBarber = widget.booking.selectedBarber;
    _anyBarber = widget.booking.anyBarber;
  }

  bool get _canContinue => _anyBarber || _selectedBarber != null;

  void _onNext() {
    if (!_canContinue) return;
    final updatedBooking = widget.booking.copyWith(
      anyBarber: _anyBarber,
      selectedBarber: _anyBarber ? null : _selectedBarber,
      clearSelectedBarber: _anyBarber,
    );
    Navigator.pushNamed(
      context,
      '/booking_date_time',
      arguments: updatedBooking,
    );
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
    final team = _resolveShop(context).team;

    return Scaffold(
      backgroundColor: palette.scaffold,
      appBar: ResponsiveLayout.isDesktopWeb(context)
          ? const WebDesktopPageBar(
              title: 'Escolha o Profissional · Passo 2 de 4',
              backLabel: 'Serviços',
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
                    'Escolha o Profissional',
                    style: AppTheme.displayStyle(
                      color: palette.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    'Passo 2 de 4',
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
            const RulerProgressBar(currentStep: 2, totalSteps: 4),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutCubic,
                decoration: BoxDecoration(
                  color: _anyBarber
                      ? palette.brandOrange.withValues(alpha: 0.08)
                      : palette.surface,
                  borderRadius: AppRadius.control,
                  border: Border.all(
                    color: _anyBarber ? palette.brandOrange : palette.border,
                    width: _anyBarber ? 1.6 : 1,
                  ),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      AppHaptics.selectionClick();
                      setState(() {
                        _anyBarber = true;
                        _selectedBarber = null;
                      });
                    },
                    borderRadius: AppRadius.control,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 22,
                            backgroundColor: AppColors.primaryOrange.withValues(
                              alpha: 0.14,
                            ),
                            child: Icon(Icons.bolt, color: palette.brandOrange),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Sem preferência',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                    color: palette.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Primeiro profissional disponível no horário',
                                  style: TextStyle(
                                    color: palette.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 180),
                            transitionBuilder: (child, anim) =>
                                ScaleTransition(scale: anim, child: child),
                            child: Icon(
                              _anyBarber
                                  ? Icons.radio_button_checked
                                  : Icons.radio_button_unchecked,
                              key: ValueKey<bool>(_anyBarber),
                              color: _anyBarber
                                  ? palette.brandOrange
                                  : palette.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: AppRefreshIndicator(
                onRefresh: _onRefresh,
                child: GridView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(24),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.8,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                  ),
                  itemCount: team.length,
                  itemBuilder: (context, index) {
                    final member = team[index];
                    final isSelected =
                        !_anyBarber && _selectedBarber?.id == member.id;

                    return AnimatedContainer(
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
                            setState(() {
                              _anyBarber = false;
                              _selectedBarber = member;
                            });
                          },
                          borderRadius: AppRadius.control,
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                CircleAvatar(
                                  radius: 36,
                                  backgroundColor: palette.surfaceElevated,
                                  backgroundImage: AppImageHelper.imageProvider(
                                    member.imageUrl,
                                  ),
                                  onBackgroundImageError:
                                      AppImageHelper.imageProvider(
                                            member.imageUrl,
                                          ) !=
                                          null
                                      ? (_, _) {}
                                      : null,
                                  child:
                                      AppImageHelper.imageProvider(
                                            member.imageUrl,
                                          ) ==
                                          null
                                      ? Icon(
                                          Icons.person,
                                          size: 36,
                                          color: palette.textMuted,
                                        )
                                      : null,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  member.name,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    color: palette.textPrimary,
                                  ),
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  member.role,
                                  style: TextStyle(
                                    color: palette.textSecondary,
                                    fontSize: 12,
                                  ),
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Icons.star,
                                      color: Colors.amber,
                                      size: 14,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      member.rating.toStringAsFixed(1),
                                      style: TextStyle(
                                        color: palette.textSecondary,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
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
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: palette.surface,
                border: Border(top: BorderSide(color: palette.border)),
              ),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: !_canContinue ? null : _onNext,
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
            ),
          ],
        ),
      ),
    );
  }
}
