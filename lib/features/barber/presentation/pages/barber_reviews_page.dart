import 'dart:async';

import 'package:barber_flow/core/presentation/widgets/app_refresh_indicator.dart';
import 'package:barber_flow/core/presentation/widgets/app_toast.dart';
import 'package:barber_flow/core/presentation/widgets/custom_button.dart';
import 'package:barber_flow/core/presentation/responsive/responsive_layout.dart';
import 'package:barber_flow/core/presentation/widgets/web_client_navbar.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/features/barber/domain/entities/barber_profile_entity.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_shop_bloc.dart';
import 'package:barber_flow/features/booking/data/services/review_service.dart';
import 'package:barber_flow/features/home/domain/entities/barber_review.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

typedef BarberReviewsStreamBuilder = Stream<List<BarberReview>> Function(
  String barberShopId,
);
typedef ReplyToReviewCallback = Future<void> Function({
  required String barberShopId,
  required String reviewId,
  required String reply,
});

class BarberReviewsPage extends StatefulWidget {
  final BarberProfileEntity profile;
  final BarberReviewsStreamBuilder? reviewsStreamBuilder;
  final ReplyToReviewCallback? onReply;

  const BarberReviewsPage({
    super.key,
    required this.profile,
    this.reviewsStreamBuilder,
    this.onReply,
  });

  @override
  State<BarberReviewsPage> createState() => _BarberReviewsPageState();
}

class _BarberReviewsPageState extends State<BarberReviewsPage> {
  StreamSubscription<List<BarberReview>>? _reviewsSub;
  List<BarberReview>? _reviews;

  @override
  void initState() {
    super.initState();
    _subscribeReviews();
  }

  @override
  void dispose() {
    _reviewsSub?.cancel();
    super.dispose();
  }

  Future<void> _subscribeReviews() {
    _reviewsSub?.cancel();
    final stream = (widget.reviewsStreamBuilder ??
            ReviewService.instance.watchShopReviews)(widget.profile.id);
    final completer = Completer<void>();

    _reviewsSub = stream.listen(
      (reviews) {
        if (mounted) {
          setState(() => _reviews = reviews);
        }
        if (!completer.isCompleted) {
          completer.complete();
        }
      },
      onError: (_) {
        if (mounted && _reviews == null) {
          setState(() => _reviews = const <BarberReview>[]);
        }
        if (!completer.isCompleted) {
          completer.complete();
        }
      },
    );

    return completer.future.timeout(
      const Duration(seconds: 4),
      onTimeout: () {},
    );
  }

  Future<void> _onRefresh() async {
    final tasks = <Future<void>>[_subscribeReviews()];
    try {
      tasks.add(context.read<BarberShopBloc>().refresh(widget.profile.ownerId));
    } catch (_) {
      // BarberShopBloc may not be provided in isolated widget tests.
    }
    await Future.wait(tasks);
  }

  Future<void> _openReplySheet(
    BuildContext context,
    BarberReview review,
  ) async {
    final replyText = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.palette.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _ReplyReviewSheet(review: review),
    );

    if (replyText == null || !context.mounted) return;

    try {
      final submit = widget.onReply ?? ReviewService.instance.replyToReview;
      await submit(
        barberShopId: widget.profile.id,
        reviewId: review.id,
        reply: replyText,
      );
      if (context.mounted) {
        AppToast.success(context, 'Resposta publicada com sucesso!');
      }
    } catch (_) {
      if (context.mounted) {
        AppToast.error(
          context,
          'Não foi possível salvar a resposta. Tente novamente.',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final reviews = _reviews;

    return Scaffold(
      backgroundColor: palette.scaffold,
      appBar: ResponsiveLayout.isDesktopWeb(context)
          ? const WebDesktopPageBar(
              title: 'Avaliações dos Clientes',
              backLabel: 'Painel',
            )
          : AppBar(
              backgroundColor: AppColors.darkNavy,
              foregroundColor: AppColors.white,
              title: const Text(
                'Avaliações dos Clientes',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
      body: reviews == null
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primaryOrange),
            )
          : _buildContent(context, reviews),
    );
  }

  Widget _buildContent(BuildContext context, List<BarberReview> reviews) {
    final palette = context.palette;
    final isDesktopWeb = ResponsiveLayout.isDesktopWeb(context);
    final averageRating = reviews.isEmpty
        ? widget.profile.rating
        : reviews.fold<double>(0.0, (s, r) => s + r.rating) / reviews.length;

    final summaryCard = Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.purpleHeaderGradient,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: Colors.amber.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.star_rounded,
              color: Colors.amber,
              size: 30,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  averageRating > 0
                      ? '${averageRating.toStringAsFixed(1)} de 5,0'
                      : 'Sem nota ainda',
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${reviews.length} ${reviews.length == 1 ? 'avaliação recebida' : 'avaliações recebidas'}',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    final emptyWidget = Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        children: [
          Icon(
            Icons.rate_review_outlined,
            size: 42,
            color: palette.textMuted,
          ),
          const SizedBox(height: 10),
          Text(
            'Nenhuma avaliação ainda',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: palette.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Quando os clientes avaliarem seus atendimentos, você poderá responder aqui.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: palette.textSecondary,
            ),
          ),
        ],
      ),
    );

    Widget buildReviewCard(BarberReview review) {
      return Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: palette.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    review.authorName,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: palette.textPrimary,
                    ),
                  ),
                ),
                Row(
                  children: [
                    ...List.generate(5, (index) {
                      return Icon(
                        index < review.rating.floor()
                            ? Icons.star_rounded
                            : Icons.star_border_rounded,
                        size: 16,
                        color: Colors.amber,
                      );
                    }),
                    const SizedBox(width: 4),
                    Text(
                      review.rating.toStringAsFixed(1),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: palette.textPrimary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            if (review.comment.trim().isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                review.comment,
                style: TextStyle(
                  fontSize: 13,
                  color: palette.textSecondary,
                  height: 1.4,
                ),
              ),
            ],
            if (review.hasReply) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: palette.surfaceElevated,
                  borderRadius: BorderRadius.circular(12),
                  border: const Border(
                    left: BorderSide(
                      color: AppColors.primaryOrange,
                      width: 3,
                    ),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Sua resposta',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: palette.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      review.barberReply!,
                      style: TextStyle(
                        fontSize: 12,
                        color: palette.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () => _openReplySheet(context, review),
                icon: Icon(
                  Icons.reply_rounded,
                  size: 16,
                  color: palette.brandOrange,
                ),
                label: Text(
                  review.hasReply ? 'Editar resposta' : 'Responder',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: palette.brandOrange,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (isDesktopWeb) {
      final repliedCount = reviews.where((r) => r.hasReply).length;
      return AppRefreshIndicator(
        onRefresh: _onRefresh,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
          child: WebContentContainer(
            maxWidth: 1120,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 330,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      summaryCard,
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: palette.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: palette.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Engajamento',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: palette.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Respondidas',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: palette.textSecondary,
                                  ),
                                ),
                                Text(
                                  '$repliedCount de ${reviews.length}',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: palette.brandOrange,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Responder aos clientes aumenta a confiança e melhora a conversão de agendamentos.',
                              style: TextStyle(
                                fontSize: 12,
                                color: palette.textSecondary,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: reviews.isEmpty
                      ? emptyWidget
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: reviews.map(buildReviewCard).toList(),
                        ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return AppRefreshIndicator(
      onRefresh: _onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: [
          summaryCard,
          const SizedBox(height: 20),
          if (reviews.isEmpty)
            emptyWidget
          else
            ...reviews.map(buildReviewCard),
        ],
      ),
    );
  }
}

class _ReplyReviewSheet extends StatefulWidget {
  final BarberReview review;

  const _ReplyReviewSheet({required this.review});

  @override
  State<_ReplyReviewSheet> createState() => _ReplyReviewSheetState();
}

class _ReplyReviewSheetState extends State<_ReplyReviewSheet> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.review.barberReply ?? '');
  }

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
                'Responder ${widget.review.authorName}',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: palette.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _controller,
                maxLines: 3,
                maxLength: 280,
                style: TextStyle(color: palette.textPrimary),
                decoration: InputDecoration(
                  hintText: 'Agradeça ou responda ao comentário do cliente...',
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
                text: 'Publicar resposta',
                onPressed: () => Navigator.pop(context, _controller.text),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
