import 'package:flutter/material.dart';
import 'package:barber_flow/core/presentation/widgets/app_network_image.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/features/auth/domain/entities/user_entity.dart';

class AccountProfileHeader extends StatelessWidget {
  final UserEntity? user;
  final VoidCallback? onChangePhoto;
  final bool isUploadingPhoto;

  const AccountProfileHeader({
    super.key,
    required this.user,
    this.onChangePhoto,
    this.isUploadingPhoto = false,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final imageProvider = AppImageHelper.imageProvider(user?.photoUrl);
    final hasPhoto = imageProvider != null;

    return Column(
      children: [
        Center(
          child: Semantics(
            button: true,
            label: 'Alterar foto de perfil',
            child: GestureDetector(
              onTap: isUploadingPhoto ? null : onChangePhoto,
              child: Stack(
                children: [
                  Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      color: palette.surfaceElevated,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.primaryOrange.withAlpha(90),
                        width: 3,
                      ),
                      image: hasPhoto
                          ? DecorationImage(
                              image: imageProvider,
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: !hasPhoto
                        ? Icon(
                            Icons.person,
                            size: 48,
                            color: palette.textMuted,
                          )
                        : null,
                  ),
                  if (isUploadingPhoto)
                    Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.45),
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: SizedBox(
                          width: 26,
                          height: 26,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: AppColors.white,
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: AppColors.primaryOrange,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.white, width: 2),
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
          ),
        ),
        const SizedBox(height: 8),
        if (onChangePhoto != null)
          Text(
            isUploadingPhoto ? 'Enviando foto...' : 'Toque para alterar a foto',
            style: TextStyle(
              fontSize: 12,
              color: palette.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        const SizedBox(height: 10),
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
