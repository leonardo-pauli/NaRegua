import 'package:barber_flow/core/platform/app_haptics.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

class AppBottomNavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;

  const AppBottomNavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
}

/// Barra de navegação inferior "Modern Barbershop":
/// superfície plana com filete de precisão deslizante em laranja queimado no topo.
class AppBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final List<AppBottomNavItem> items;
  final ValueChanged<int> onTap;

  const AppBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.items,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        border: Border(top: BorderSide(color: palette.border, width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final count = items.length;
            final itemWidth = count > 0 ? constraints.maxWidth / count : 0.0;
            const barWidth = 32.0;
            final barLeft =
                (currentIndex * itemWidth) + ((itemWidth - barWidth) / 2);

            return Stack(
              children: [
                // Filete geométrico superior "na régua"
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  left: barLeft.clamp(0.0, constraints.maxWidth),
                  top: 0,
                  child: Container(
                    width: barWidth,
                    height: 2.5,
                    color: palette.brandOrange,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 8, bottom: 6),
                  child: Row(
                    children: List.generate(items.length, (index) {
                      final item = items[index];
                      final selected = index == currentIndex;
                      final activeColor = context.isDarkMode
                          ? palette.brandOrange
                          : AppColors.darkNavy;

                      return Expanded(
                        child: Semantics(
                          button: true,
                          selected: selected,
                          label: item.label,
                          child: InkWell(
                            onTap: () {
                              if (!selected) {
                                AppHaptics.selectionClick();
                                onTap(index);
                              }
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    selected ? item.activeIcon : item.icon,
                                    size: 22,
                                    color: selected
                                        ? activeColor
                                        : palette.textMuted,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    item.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: selected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      letterSpacing: selected ? 0.15 : 0.0,
                                      color: selected
                                          ? activeColor
                                          : palette.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
