import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Brand-styled [RefreshIndicator] used consistently across stateful screens.
class AppRefreshIndicator extends StatelessWidget {
  final Future<void> Function() onRefresh;
  final Widget child;
  final double edgeOffset;

  const AppRefreshIndicator({
    super.key,
    required this.onRefresh,
    required this.child,
    this.edgeOffset = 0.0,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return RefreshIndicator(
      onRefresh: onRefresh,
      color: palette.brandOrange,
      backgroundColor: palette.surface,
      edgeOffset: edgeOffset,
      child: child,
    );
  }
}

/// Ensures non-scrollable empty/error states remain pull-to-refresh draggable.
class ScrollableRefreshEmpty extends StatelessWidget {
  final Widget child;

  const ScrollableRefreshEmpty({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(child: child),
          ),
        );
      },
    );
  }
}
