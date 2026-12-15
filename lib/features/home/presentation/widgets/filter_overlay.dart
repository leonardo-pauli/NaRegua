import 'package:flutter/material.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/core/presentation/widgets/custom_button.dart';
import 'package:barber_flow/features/home/domain/entities/barber_filter.dart';

class FilterOverlay extends StatefulWidget {
  final BarberFilterCriteria initialCriteria;

  const FilterOverlay({
    super.key,
    this.initialCriteria = const BarberFilterCriteria(),
  });

  @override
  State<FilterOverlay> createState() => _FilterOverlayState();

  static Future<BarberFilterCriteria?> show(
    BuildContext context, {
    BarberFilterCriteria initialCriteria = const BarberFilterCriteria(),
  }) {
    return showModalBottomSheet<BarberFilterCriteria>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => FilterOverlay(initialCriteria: initialCriteria),
    );
  }
}

class _FilterOverlayState extends State<FilterOverlay> {
  final List<String> categories = [
    'Corte básico',
    'Coloração',
    'Tratamento',
    'Massagem',
    'Corte infantil',
  ];
  String? selectedCategory;
  late double rating;
  late bool onlyOpenNow;

  late final TextEditingController _minDistanceController;
  late final TextEditingController _maxDistanceController;

  @override
  void initState() {
    super.initState();
    selectedCategory = widget.initialCriteria.category;
    rating = widget.initialCriteria.minRating;
    onlyOpenNow = widget.initialCriteria.onlyOpenNow;
    _minDistanceController = TextEditingController(
      text: widget.initialCriteria.minDistanceKm.toStringAsFixed(1),
    );
    _maxDistanceController = TextEditingController(
      text: widget.initialCriteria.maxDistanceKm.toStringAsFixed(0),
    );
  }

  @override
  void dispose() {
    _minDistanceController.dispose();
    _maxDistanceController.dispose();
    super.dispose();
  }

  void _onReset() {
    setState(() {
      selectedCategory = null;
      rating = 1.0;
      onlyOpenNow = false;
      _minDistanceController.text = '0.0';
      _maxDistanceController.text = '20';
    });
  }

  void _onApply() {
    final minDist =
        double.tryParse(_minDistanceController.text.replaceAll(',', '.')) ??
            0.0;
    final maxDist =
        double.tryParse(_maxDistanceController.text.replaceAll(',', '.')) ??
            20.0;

    Navigator.pop(
      context,
      BarberFilterCriteria(
        category: selectedCategory,
        minRating: rating,
        minDistanceKm: minDist < 0 ? 0.0 : minDist,
        maxDistanceKm: maxDist < minDist ? minDist : maxDist,
        onlyOpenNow: onlyOpenNow,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
      ),
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: 24 + bottomInset,
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(palette),
              const SizedBox(height: 24),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  'Disponível agora (Aberto)',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: palette.textPrimary,
                  ),
                ),
                value: onlyOpenNow,
                activeTrackColor: AppColors.primaryOrange,
                onChanged: (value) {
                  setState(() {
                    onlyOpenNow = value;
                  });
                },
              ),
              const SizedBox(height: 20),
              _buildCategories(palette),
              const SizedBox(height: 28),
              _buildRating(palette),
              const SizedBox(height: 28),
              _buildDistance(palette),
              const SizedBox(height: 36),
              CustomButton(
                text: 'Aplicar',
                onPressed: _onApply,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(AppPalette palette) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primaryOrange.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.tune,
                color: AppColors.primaryOrange,
                size: 20,
              ),
            ),
            const SizedBox(width: 16),
            Text(
              'Filtro',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: palette.textPrimary,
              ),
            ),
          ],
        ),
        Row(
          children: [
            TextButton(
              onPressed: _onReset,
              child: Text(
                'Limpar',
                style: TextStyle(
                  color: palette.brandOrange,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 4),
            Material(
              color: palette.surfaceElevated,
              shape: const CircleBorder(),
              child: InkWell(
                onTap: () => Navigator.pop(context),
                customBorder: const CircleBorder(),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Icon(Icons.close, size: 16, color: palette.textSecondary),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCategories(AppPalette palette) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Categoria Geral',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: palette.textPrimary,
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: categories.map((category) {
            final isSelected = selectedCategory == category;
            return ChoiceChip(
              label: Text(category),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  selectedCategory = selected ? category : null;
                });
              },
              selectedColor: palette.brandPurple.withValues(alpha: 0.14),
              backgroundColor: Colors.transparent,
              labelStyle: TextStyle(
                color: isSelected ? palette.brandPurple : palette.textSecondary,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                fontSize: 14,
              ),
              shape: RoundedRectangleBorder(
                side: BorderSide(
                  color: isSelected ? palette.brandPurple : palette.border,
                  width: 1.5,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              showCheckmark: false,
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildRating(AppPalette palette) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Avaliação',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: palette.textPrimary,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            ...List.generate(5, (index) {
              return Icon(
                Icons.star,
                color: index < rating.floor()
                    ? Colors.amber
                    : palette.border,
                size: 28,
              );
            }),
            const SizedBox(width: 8),
            Text(
              '(${rating.toStringAsFixed(1)})',
              style: TextStyle(
                color: palette.textSecondary,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SliderTheme(
          data: SliderThemeData(
            trackHeight: 4,
            activeTrackColor: palette.brandOrange,
            inactiveTrackColor: palette.border,
            thumbColor: palette.brandOrange,
            overlayColor: palette.brandOrange.withValues(alpha: 0.16),
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
          ),
          child: Slider(
            value: rating,
            min: 1,
            max: 5,
            divisions: 40,
            onChanged: (value) {
              setState(() {
                rating = value;
              });
            },
          ),
        ),
      ],
    );
  }

  Widget _buildDistance(AppPalette palette) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Distância',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: palette.textPrimary,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            _buildDistanceInput('Mínima', _minDistanceController, palette),
            const SizedBox(width: 16),
            Text(
              '-',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w300,
                color: palette.textPrimary,
              ),
            ),
            const SizedBox(width: 16),
            _buildDistanceInput('Máxima', _maxDistanceController, palette),
          ],
        ),
      ],
    );
  }

  Widget _buildDistanceInput(
    String label,
    TextEditingController controller,
    AppPalette palette,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: palette.textMuted,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Container(
              width: 60,
              height: 44,
              decoration: BoxDecoration(
                color: palette.surfaceElevated,
                border: Border.all(color: palette.border),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: TextField(
                  controller: controller,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: palette.textPrimary,
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    filled: false,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'km',
              style: TextStyle(
                fontSize: 14,
                color: palette.textPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
