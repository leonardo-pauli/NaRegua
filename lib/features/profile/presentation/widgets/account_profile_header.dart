import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/features/auth/domain/entities/user_entity.dart';

class AccountProfileHeader extends StatelessWidget {
  final UserEntity? user;

  const AccountProfileHeader({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final hasPhoto = user?.photoUrl != null && user!.photoUrl!.isNotEmpty;

    return Column(
      children: [
        Center(
          child: Stack(
            children: [
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: AppColors.scaffoldBg,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.primaryOrange.withAlpha(50),
                    width: 3,
                  ),
                  image: hasPhoto
                      ? DecorationImage(
                          image: CachedNetworkImageProvider(user!.photoUrl!),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: !hasPhoto
                    ? const Icon(
                        Icons.person,
                        size: 48,
                        color: AppColors.textLightGray,
                      )
                    : null,
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                    color: AppColors.primaryOrange,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.camera_alt,
                    color: AppColors.white,
                    size: 16,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.primaryOrange.withAlpha(25),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.verified_user,
                  color: AppColors.primaryOrange,
                  size: 14,
                ),
                const SizedBox(width: 6),
                Text(
                  user?.role == 'barber' ? 'Barbeiro' : 'Cliente',
                  style: const TextStyle(
                    color: AppColors.primaryOrange,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
