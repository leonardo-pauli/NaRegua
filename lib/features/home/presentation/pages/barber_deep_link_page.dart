import 'package:barber_flow/core/constants/app_constants.dart';
import 'package:barber_flow/core/routes/app_router.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/features/home/data/models/barber_shop_model.dart';
import 'package:barber_flow/features/home/domain/entities/barber_shop.dart';
import 'package:barber_flow/features/home/presentation/cubit/home_barbers_cubit.dart';
import 'package:barber_flow/features/home/presentation/pages/barber_detail_page.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Resolves a direct URL like `/barbearia/<id>` (common on Web when opening
/// shared WhatsApp/Instagram links) and renders [BarberDetailPage].
class BarberDeepLinkPage extends StatefulWidget {
  final String barberShopId;

  const BarberDeepLinkPage({super.key, required this.barberShopId});

  @override
  State<BarberDeepLinkPage> createState() => _BarberDeepLinkPageState();
}

class _BarberDeepLinkPageState extends State<BarberDeepLinkPage> {
  BarberShop? _resolvedShop;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _resolveShop();
  }

  Future<void> _resolveShop() async {
    final fromCubit = _findInCubit();
    if (fromCubit != null) {
      if (mounted) {
        setState(() {
          _resolvedShop = fromCubit;
          _isLoading = false;
        });
      }
      return;
    }

    try {
      final doc = await FirebaseFirestore.instance
          .collection(AppConstants.barbersCollection)
          .doc(widget.barberShopId)
          .get();
      if (!mounted) return;
      if (doc.exists && doc.data() != null) {
        setState(() {
          _resolvedShop = BarberShopModel.fromFirestoreMap(
            doc.data()!,
            documentId: doc.id,
          );
          _isLoading = false;
        });
        return;
      }
    } catch (_) {
      // Fall through to not-found UI.
    }

    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  BarberShop? _findInCubit() {
    try {
      final state = context.read<HomeBarbersCubit>().state;
      if (state is HomeBarbersLoaded) {
        for (final shop in state.shops) {
          if (shop.id == widget.barberShopId) return shop;
        }
      }
    } catch (_) {
      // HomeBarbersCubit may not be provided in isolated widget tests.
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    if (_resolvedShop != null) {
      return BarberDetailPage(barberShop: _resolvedShop!);
    }

    final palette = context.palette;
    return Scaffold(
      backgroundColor: palette.scaffold,
      appBar: AppBar(
        backgroundColor: palette.scaffold,
        elevation: 0,
        iconTheme: IconThemeData(color: palette.textPrimary),
        title: Text(
          'Barbearia',
          style: TextStyle(
            color: palette.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Center(
        child: _isLoading
            ? const CircularProgressIndicator(color: AppColors.primaryOrange)
            : Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.storefront_outlined,
                      size: 56,
                      color: palette.textMuted,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Barbearia não encontrada',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: palette.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Este link pode estar expirado ou a barbearia não está mais disponível.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: palette.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pushNamedAndRemoveUntil(
                          context,
                          AppRouter.home,
                          (_) => false,
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryOrange,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Explorar Barbearias'),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
