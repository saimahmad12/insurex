import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

class SellerFilterTabs<F extends Enum> extends StatelessWidget {
  const SellerFilterTabs({
    required this.filters,
    required this.selectedFilter,
    required this.labelOf,
    required this.onSelected,
    this.countOf,
    super.key,
  });

  final List<F> filters;
  final F selectedFilter;
  final String Function(F filter) labelOf;
  final int Function(F filter)? countOf;
  final ValueChanged<F> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: <Widget>[
          for (final F filter in filters)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: _FilterTab(
                key: Key('seller_filter_${filter.name}'),
                label: countOf == null
                    ? labelOf(filter)
                    : '${labelOf(filter)} (${countOf!(filter)})',
                selected: filter == selectedFilter,
                onPressed: () => onSelected(filter),
              ),
            ),
        ],
      ),
    );
  }
}

class _FilterTab extends StatelessWidget {
  const _FilterTab({
    required this.label,
    required this.selected,
    required this.onPressed,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final BorderRadius borderRadius = BorderRadius.circular(20);
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected
            ? AppColors.blue
            : AppColors.blue.withValues(alpha: 0.06),
        shape: RoundedRectangleBorder(
          borderRadius: borderRadius,
          side: BorderSide(color: AppColors.blue.withValues(alpha: 0.28)),
        ),
        child: InkWell(
          borderRadius: borderRadius,
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Text(
              label,
              style: TextStyle(
                color: selected ? AppColors.white : AppColors.blue,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
