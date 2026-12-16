import 'package:barber_flow/core/presentation/responsive/responsive_layout.dart';
import 'package:barber_flow/core/presentation/widgets/app_network_image.dart';
import 'package:barber_flow/core/presentation/widgets/app_toast.dart';
import 'package:barber_flow/core/presentation/widgets/creative_ui_widgets.dart';
import 'package:barber_flow/core/presentation/widgets/custom_button.dart';
import 'package:barber_flow/core/routes/app_router.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/features/auth/domain/entities/user_entity.dart';
import 'package:barber_flow/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:barber_flow/features/auth/presentation/bloc/auth_state.dart';
import 'package:barber_flow/features/booking/data/services/review_service.dart';
import 'package:barber_flow/features/home/domain/entities/barber_review.dart';
import 'package:barber_flow/features/home/domain/entities/barber_shop.dart';
import 'package:barber_flow/features/home/presentation/cubit/home_barbers_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

typedef CommentReplySubmitter = Future<void> Function({
  required String barberShopId,
  required String reviewId,
  required String authorId,
  required String authorName,
  required String authorImageUrl,
  required String text,
  required bool isShopOwner,
});

class BarberReviewTab extends StatelessWidget {
  final BarberShop barberShop;
  final CommentReplySubmitter? onSubmitReply;

  const BarberReviewTab({
    super.key,
    required this.barberShop,
    this.onSubmitReply,
  });

  UserEntity? _resolveCurrentUser(BuildContext context) {
    try {
      final state = context.read<AuthBloc>().state;
      if (state is AuthSuccess) return state.user;
    } catch (_) {
      // AuthBloc may not be provided in isolated widget tests.
    }
    return null;
  }

  Future<void> _handleReplyTap(
    BuildContext context,
    BarberReview review,
  ) async {
    final user = _resolveCurrentUser(context);
    if (user == null) {
      if (ResponsiveLayout.isDesktopWeb(context)) {
        AppToast.info(context, 'Faça login para responder aos comentários.');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Faça login para responder aos comentários.'),
            action: SnackBarAction(
              label: 'Entrar',
              textColor: AppColors.primaryOrange,
              onPressed: () {
                Navigator.pushNamed(context, AppRouter.login);
              },
            ),
          ),
        );
      }
      return;
    }

    final replyText = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.palette.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _CommentReplySheet(authorName: review.authorName),
    );

    if (replyText == null || replyText.trim().isEmpty || !context.mounted) {
      return;
    }

    final isShopOwner = user.uid == barberShop.id;
    try {
      final submit = onSubmitReply ?? ReviewService.instance.addCommentReply;
      await submit(
        barberShopId: barberShop.id,
        reviewId: review.id,
        authorId: user.uid,
        authorName: isShopOwner ? barberShop.name : user.displayName,
        authorImageUrl: isShopOwner ? barberShop.imageUrl : (user.photoUrl ?? ''),
        text: replyText.trim(),
        isShopOwner: isShopOwner,
      );

      if (!context.mounted) return;
      try {
        await context.read<HomeBarbersCubit>().refresh();
      } catch (_) {}

      if (!context.mounted) return;
      AppToast.success(context, 'Resposta enviada!');
    } catch (_) {
      if (!context.mounted) return;
      AppToast.error(
        context,
        'Não foi possível enviar sua resposta. Tente novamente.',
      );
    }
  }

  double get _effectiveRating {
    if (barberShop.reviews.isEmpty) {
      return barberShop.reviewsCount > 0 ? barberShop.rating : 0.0;
    }
    final total = barberShop.reviews.fold<double>(
      0.0,
      (sum, item) => sum + item.rating,
    );
    return total / barberShop.reviews.length;
  }

  int get _effectiveCount =>
      barberShop.reviews.isNotEmpty
          ? barberShop.reviews.length
          : barberShop.reviewsCount;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final avgRating = _effectiveRating;
    final count = _effectiveCount;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Avaliações',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: palette.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: palette.surfaceElevated,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: palette.border),
          ),
          child: Row(
            children: [
              Text(
                count > 0 ? avgRating.toStringAsFixed(1) : '0.0',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: palette.textPrimary,
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _StarRatingRow(rating: avgRating, size: 18),
                  const SizedBox(height: 3),
                  Text(
                    count == 0
                        ? 'Nenhuma avaliação ainda'
                        : '$count ${count == 1 ? 'avaliação' : 'avaliações'}',
                    style: TextStyle(
                      fontSize: 12,
                      color: palette.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        if (barberShop.reviews.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 18),
              child: Column(
                children: [
                  const LayeredEmptyMedallion(
                    icon: Icons.star_outline_rounded,
                    size: 64,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Seja o primeiro a avaliar após seu atendimento.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: palette.textSecondary, fontSize: 13),
                  ),
                ],
              ),
            ),
          )
        else
          ...barberShop.reviews.map(
            (review) => Padding(
              padding: const EdgeInsets.only(bottom: 22),
              child: _buildReviewItem(context, review),
            ),
          ),
      ],
    );
  }

  Widget _buildReviewItem(BuildContext context, BarberReview review) {
    final palette = context.palette;
    final imageProvider = AppImageHelper.imageProvider(review.authorImageUrl);
    final replies = review.allReplies;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 20,
          backgroundColor: palette.surfaceElevated,
          backgroundImage: imageProvider,
          onBackgroundImageError:
              imageProvider != null ? (exception, stackTrace) {} : null,
          child: imageProvider == null
              ? Icon(Icons.person, size: 20, color: palette.textMuted)
              : null,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      review.authorName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: palette.textPrimary,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  _StarRatingRow(rating: review.rating, size: 14),
                  const SizedBox(width: 4),
                  Text(
                    review.rating.toStringAsFixed(1),
                    style: TextStyle(
                      color: palette.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              if (review.comment.trim().isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  review.comment,
                  style: TextStyle(
                    color: palette.textSecondary,
                    fontSize: 13.5,
                    height: 1.4,
                  ),
                ),
              ],
              const SizedBox(height: 6),
              InkWell(
                onTap: () => _handleReplyTap(context, review),
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 4,
                    horizontal: 2,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.reply_rounded,
                        size: 14,
                        color: palette.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Responder',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: palette.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (replies.isNotEmpty) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.only(left: 10),
                  decoration: BoxDecoration(
                    border: Border(
                      left: BorderSide(
                        color: palette.border,
                        width: 1.5,
                      ),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: replies
                        .map((reply) => _NestedReplyItem(reply: reply))
                        .toList(),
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

class _StarRatingRow extends StatelessWidget {
  final double rating;
  final double size;

  const _StarRatingRow({required this.rating, required this.size});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        final starNumber = index + 1;
        final IconData icon;
        if (rating >= starNumber - 0.25) {
          icon = Icons.star_rounded;
        } else if (rating >= starNumber - 0.75) {
          icon = Icons.star_half_rounded;
        } else {
          icon = Icons.star_border_rounded;
        }
        return Icon(icon, size: size, color: Colors.amber);
      }),
    );
  }
}

class _NestedReplyItem extends StatelessWidget {
  final BarberReviewReply reply;

  const _NestedReplyItem({required this.reply});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final avatarProvider = AppImageHelper.imageProvider(reply.authorImageUrl);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Icon(
              Icons.subdirectory_arrow_right_rounded,
              size: 13,
              color: palette.textMuted,
            ),
          ),
          const SizedBox(width: 4),
          CircleAvatar(
            radius: 11,
            backgroundColor: reply.isShopOwner
                ? palette.brandPurple.withValues(alpha: 0.16)
                : palette.surfaceElevated,
            backgroundImage: avatarProvider,
            onBackgroundImageError:
                avatarProvider != null ? (_, _) {} : null,
            child: avatarProvider == null
                ? Icon(
                    reply.isShopOwner
                        ? Icons.storefront_rounded
                        : Icons.person,
                    size: 12,
                    color: reply.isShopOwner
                        ? palette.brandPurple
                        : palette.textMuted,
                  )
                : null,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        reply.authorName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: palette.textPrimary,
                        ),
                      ),
                    ),
                    if (reply.isShopOwner) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryOrange.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'Barbearia',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: palette.brandOrange,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  reply.text,
                  style: TextStyle(
                    fontSize: 12,
                    color: palette.textSecondary,
                    height: 1.35,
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

class _CommentReplySheet extends StatefulWidget {
  final String authorName;

  const _CommentReplySheet({required this.authorName});

  @override
  State<_CommentReplySheet> createState() => _CommentReplySheetState();
}

class _CommentReplySheetState extends State<_CommentReplySheet> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: palette.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Responder a ${widget.authorName}',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: palette.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _controller,
                autofocus: true,
                maxLines: 3,
                maxLength: 240,
                style: TextStyle(color: palette.textPrimary),
                decoration: InputDecoration(
                  hintText: 'Escreva sua resposta...',
                  filled: true,
                  fillColor: palette.surfaceElevated,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              CustomButton(
                text: 'Enviar resposta',
                onPressed: () {
                  final text = _controller.text.trim();
                  if (text.isEmpty) return;
                  Navigator.pop(context, text);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
