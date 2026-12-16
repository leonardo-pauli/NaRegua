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

/// Creative, theme-aware bottom navigation bar with animated orange pill
/// highlight and subtle haptic feedback.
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
        boxShadow: [
          if (!context.isDarkMode)
            BoxShadow(
              color: palette.cardShadow,
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final count = items.length;
              final itemWidth = count > 0 ? constraints.maxWidth / count : 0.0;
              const pillWidth = 56.0;
              final pillLeft =
                  (currentIndex * itemWidth) + ((itemWidth - pillWidth) / 2);

              return Stack(
                alignment: Alignment.topLeft,
                children: [
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeOutCubic,
                    left: pillLeft.clamp(0.0, constraints.maxWidth),
                    top: 4,
                    child: Container(
                      width: pillWidth,
                      height: 32,
                      decoration: BoxDecoration(
                        color: palette.brandOrange.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                  Row(
                    children: List.generate(items.length, (index) {
                      final item = items[index];
                      final selected = index == currentIndex;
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
                            borderRadius: BorderRadius.circular(16),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  SizedBox(
                                    height: 32,
                                    child: Center(
                                      child: AnimatedSwitcher(
                                        duration: const Duration(
                                          milliseconds: 200,
                                        ),
                                        switchInCurve: Curves.easeOutCubic,
                                        switchOutCurve: Curves.easeInCubic,
                                        transitionBuilder: (child, anim) {
                                          return FadeTransition(
                                            opacity: anim,
                                            child: ScaleTransition(
                                              scale: Tween<double>(
                                                begin: 0.84,
                                                end: 1.0,
                                              ).animate(anim),
                                              child: child,
                                            ),
                                          );
                                        },
                                        child: Icon(
                                          selected
                                              ? item.activeIcon
                                              : item.icon,
                                          key: ValueKey<bool>(selected),
                                          size: selected ? 23 : 21.5,
                                          color: selected
                                              ? palette.brandOrange
                                              : palette.textMuted,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  AnimatedDefaultTextStyle(
                                    duration: const Duration(milliseconds: 200),
                                    curve: Curves.easeOutCubic,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: selected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: selected
                                          ? palette.brandOrange
                                          : palette.textMuted,
                                    ),
                                    child: Text(
                                      item.label,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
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
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
