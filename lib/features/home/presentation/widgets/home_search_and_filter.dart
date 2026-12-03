import 'package:flutter/material.dart';
import 'package:barber_flow/core/routes/app_router.dart';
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
    const primaryColor = Color(0xFF322C5C);

    return Row(
      children: [
        Expanded(
          child: Container(
            height: 52,
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(12),
            ),
            child: TextField(
              controller: _controller,
              onSubmitted: _submitSearch,
              onTapOutside: (event) =>
                  FocusManager.instance.primaryFocus?.unfocus(),
              textInputAction: TextInputAction.search,
              decoration: const InputDecoration(
                hintText: 'Buscar barbeiros, serviços...',
                hintStyle: TextStyle(color: Colors.grey, fontSize: 14),
                prefixIcon: Icon(Icons.search, color: Colors.grey),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Material(
          color: primaryColor,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            onTap: _openFilter,
            borderRadius: BorderRadius.circular(12),
            child: const SizedBox(
              height: 52,
              width: 52,
              child: Icon(Icons.tune, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }
}
