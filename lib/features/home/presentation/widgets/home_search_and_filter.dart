import 'package:flutter/material.dart';
import 'package:barber_flow/features/home/presentation/widgets/filter_overlay.dart';

class HomeSearchAndFilter extends StatelessWidget {
  const HomeSearchAndFilter({super.key});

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
            onTap: () => FilterOverlay.show(context),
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
