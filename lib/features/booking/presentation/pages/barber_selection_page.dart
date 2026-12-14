import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:barber_flow/core/presentation/widgets/app_network_image.dart';
import 'package:barber_flow/core/presentation/widgets/app_refresh_indicator.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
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
    widget.booking.anyBarber = _anyBarber;
    widget.booking.selectedBarber = _anyBarber ? null : _selectedBarber;
    Navigator.pushNamed(
      context,
      '/booking_date_time',
      arguments: widget.booking,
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
    final team = _resolveShop(context).team;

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
              'Escolha o Profissional',
              style: TextStyle(
                color: Colors.black,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Passo 2 de 4',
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
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
            child: Material(
              color: _anyBarber
                  ? AppColors.darkNavy.withValues(alpha: 0.05)
                  : Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: _anyBarber ? AppColors.darkNavy : Colors.grey[200]!,
                  width: _anyBarber ? 2 : 1,
                ),
              ),
              child: InkWell(
                onTap: () {
                  setState(() {
                    _anyBarber = true;
                    _selectedBarber = null;
                  });
                },
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: AppColors.darkNavy.withValues(
                          alpha: 0.1,
                        ),
                        child: const Icon(
                          Icons.bolt,
                          color: AppColors.darkNavy,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Sem preferência',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                color: AppColors.darkNavy,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Primeiro profissional disponível no horário',
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        _anyBarber
                            ? Icons.radio_button_checked
                            : Icons.radio_button_unchecked,
                        color: _anyBarber
                            ? AppColors.darkNavy
                            : Colors.grey[400],
                      ),
                    ],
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
                final isSelected = !_anyBarber && _selectedBarber?.id == member.id;

                return Material(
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
                        _anyBarber = false;
                        _selectedBarber = member;
                      });
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircleAvatar(
                            radius: 36,
                            backgroundColor: AppColors.scaffoldBg,
                            backgroundImage: AppImageHelper.imageProvider(
                              member.imageUrl,
                            ),
                            onBackgroundImageError:
                                AppImageHelper.imageProvider(member.imageUrl) !=
                                        null
                                    ? (_, _) {}
                                    : null,
                            child: AppImageHelper.imageProvider(
                                      member.imageUrl,
                                    ) ==
                                    null
                                ? const Icon(
                                    Icons.person,
                                    size: 36,
                                    color: AppColors.textLightGray,
                                  )
                                : null,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            member.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: AppColors.darkNavy,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            member.role,
                            style: TextStyle(
                              color: Colors.grey[500],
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
                                  color: Colors.grey[600],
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
                );
              },
              ),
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
                onPressed: !_canContinue ? null : _onNext,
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
