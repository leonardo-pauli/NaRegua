import 'package:flutter/material.dart';
import 'package:barber_flow/core/presentation/widgets/app_animations.dart';
import 'package:barber_flow/core/routes/app_router.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/features/home/presentation/pages/explore_barbers_page.dart';
import 'package:barber_flow/features/home/presentation/widgets/filter_overlay.dart';

class HomeSearchAndFilter extends StatefulWidget {
  const HomeSearchAndFilter({super.key});

  @override
  State<HomeSearchAndFilter> createState() => _HomeSearchAndFilterState();
}

class _HomeSearchAndFilterState extends State<HomeSearchAndFilter> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submitSearch(String value) {
    Navigator.pushNamed(
      context,
      AppRouter.exploreBarbers,
      arguments: ExploreBarbersArgs(initialQuery: value.trim()),
    );
  }

  Future<void> _openFilter() async {
    final criteria = await FilterOverlay.show(context);
    if (criteria != null && mounted) {
      Navigator.pushNamed(
        context,
        AppRouter.exploreBarbers,
        arguments: ExploreBarbersArgs(
          initialQuery: _controller.text.trim(),
          initialCriteria: criteria,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Row(
      children: [
        Expanded(
          child: Container(
            height: 52,
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: palette.border),
              boxShadow: [
                if (!context.isDarkMode)
                  BoxShadow(
                    color: palette.cardShadow,
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
              ],
            ),
            child: TextField(
              controller: _controller,
              onSubmitted: _submitSearch,
              onTapOutside: (event) =>
                  FocusManager.instance.primaryFocus?.unfocus(),
              textInputAction: TextInputAction.search,
              style: TextStyle(color: palette.textPrimary, fontSize: 14),
              decoration: InputDecoration(
                filled: false,
                hintText: 'Buscar barbeiros, serviços...',
                hintStyle: TextStyle(color: palette.textMuted, fontSize: 14),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: palette.brandOrange,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 15),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        BouncyTap(
          onTap: _openFilter,
          child: Container(
            height: 52,
            width: 52,
            decoration: BoxDecoration(
              gradient: context.isDarkMode
                  ? AppColors.orangeAccentGradient
                  : AppColors.purpleHeaderGradient,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: (context.isDarkMode
                          ? AppColors.primaryOrange
                          : AppColors.darkNavy)
                      .withValues(alpha: 0.25),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(Icons.tune_rounded, color: Colors.white),
          ),
        ),
      ],
    );
  }
}
