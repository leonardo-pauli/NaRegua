import 'package:barber_flow/core/presentation/widgets/custom_button.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/features/barber/domain/entities/appointment_entity.dart';
import 'package:flutter/material.dart';

typedef ReviewSubmitCallback = Future<void> Function(
  double rating,
  String comment,
);

class PostServiceReviewSheet extends StatefulWidget {
  final AppointmentEntity appointment;
  final ReviewSubmitCallback onSubmit;

  const PostServiceReviewSheet({
    super.key,
    required this.appointment,
    required this.onSubmit,
  });

  @override
  State<PostServiceReviewSheet> createState() => _PostServiceReviewSheetState();
}

class _PostServiceReviewSheetState extends State<PostServiceReviewSheet> {
  final _commentController = TextEditingController();
  int _selectedStars = 0;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  String get _ratingLabel {
    return switch (_selectedStars) {
      1 => 'Ruim',
      2 => 'Regular',
      3 => 'Bom',
      4 => 'Muito bom',
      5 => 'Excelente!',
      _ => 'Toque nas estrelas para avaliar',
    };
  }

  Future<void> _handleSubmit() async {
    if (_selectedStars < 1 || _isSubmitting) return;
    setState(() => _isSubmitting = true);

    try {
      await widget.onSubmit(
        _selectedStars.toDouble(),
        _commentController.text.trim(),
      );
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      debugPrint('Failed to submit post-service review: $e');
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Não foi possível enviar sua avaliação. Tente novamente.',
          ),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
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
              const SizedBox(height: 18),
              Text(
                'Como foi seu atendimento?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: palette.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                widget.appointment.barberShopName,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: palette.brandOrange,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${widget.appointment.servicesSummary} • ${widget.appointment.formattedDate} às ${widget.appointment.scheduledTime}',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: palette.textSecondary,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) {
                  final star = index + 1;
                  final filled = star <= _selectedStars;
                  return IconButton(
                    key: ValueKey('review_star_$star'),
                    onPressed: _isSubmitting
                        ? null
                        : () => setState(() => _selectedStars = star),
                    iconSize: 38,
                    icon: Icon(
                      filled ? Icons.star_rounded : Icons.star_border_rounded,
                      color: filled ? Colors.amber : palette.textMuted,
                    ),
                  );
                }),
              ),
              Text(
                _ratingLabel,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: _selectedStars > 0
                      ? palette.textPrimary
                      : palette.textSecondary,
                ),
              ),
              const SizedBox(height: 18),
              TextField(
                controller: _commentController,
                enabled: !_isSubmitting,
                maxLines: 3,
                maxLength: 280,
                style: TextStyle(color: palette.textPrimary),
                decoration: InputDecoration(
                  hintText: 'Conte como foi sua experiência (opcional)',
                  filled: true,
                  fillColor: palette.surfaceElevated,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              CustomButton(
                text: _isSubmitting ? 'Enviando...' : 'Enviar avaliação',
                onPressed: (_selectedStars >= 1 && !_isSubmitting)
                    ? _handleSubmit
                    : null,
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed:
                    _isSubmitting ? null : () => Navigator.pop(context, false),
                child: Text(
                  'Ignorar',
                  style: TextStyle(
                    color: palette.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
