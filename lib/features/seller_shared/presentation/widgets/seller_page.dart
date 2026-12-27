import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/glass_background.dart';

/// Scrollable seller page body with the shared background and width limit.
class SellerPage extends StatelessWidget {
  const SellerPage({required this.children, this.onRefresh, super.key});

  final List<Widget> children;
  final RefreshCallback? onRefresh;

  @override
  Widget build(BuildContext context) {
    final Widget scrollView = SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      ),
    );

    // The transparent Material lets ink effects paint above the background.
    return GlassBackground(
      child: Material(
        type: MaterialType.transparency,
        child: SafeArea(
          child: onRefresh == null
              ? scrollView
              : RefreshIndicator(
                  color: AppColors.blue,
                  backgroundColor: AppColors.white,
                  onRefresh: onRefresh!,
                  child: scrollView,
                ),
        ),
      ),
    );
  }
}
