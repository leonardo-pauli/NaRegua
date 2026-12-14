import 'package:flutter/material.dart';
import 'package:barber_flow/core/presentation/widgets/app_network_image.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/features/home/domain/entities/barber_shop.dart';

class BarberReviewTab extends StatelessWidget {
  final BarberShop barberShop;

  const BarberReviewTab({super.key, required this.barberShop});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (barberShop.reviews.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Text(
                'Nenhuma avaliação ainda.',
                style: TextStyle(color: Colors.grey[400]),
              ),
            ),
          )
        else
          ...barberShop.reviews.map(
            (review) => Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: _buildReviewItem(
                review.authorName,
                review.rating,
                review.comment,
                review.authorImageUrl,
                barberReply: review.barberReply,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildReviewItem(
    String name,
    double rating,
    String review,
    String imageUrl, {
    String? barberReply,
  }) {
    final hasReply = (barberReply ?? '').trim().isNotEmpty;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 24,
          backgroundColor: AppColors.scaffoldBg,
          backgroundImage: AppImageHelper.imageProvider(imageUrl),
          onBackgroundImageError:
              AppImageHelper.imageProvider(imageUrl) != null
                  ? (exception, stackTrace) {}
                  : null,
          child: AppImageHelper.imageProvider(imageUrl) == null
              ? const Icon(Icons.person, color: AppColors.textLightGray)
              : null,
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkNavy,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  ...List.generate(5, (index) {
                    return Icon(
                      index < rating.floor() ? Icons.star : Icons.star_border,
                      size: 14,
                      color: Colors.amber,
                    );
                  }),
                  const SizedBox(width: 6),
                  Text(
                    '(${rating.toStringAsFixed(1)})',
                    style: TextStyle(color: Colors.grey[500], fontSize: 12),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (review.trim().isNotEmpty)
                Text(
                  review,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              if (hasReply) ...[
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.inputFill,
                    borderRadius: BorderRadius.circular(12),
                    border: Border(
                      left: BorderSide(
                        color: AppColors.primaryOrange,
                        width: 3,
                      ),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Resposta da barbearia',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.darkNavy,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        barberReply!.trim(),
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textDark,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
