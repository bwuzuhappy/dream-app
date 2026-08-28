import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_constants.dart';
import '../constants/app_strings.dart';

/// A search input with an optional filter toggle button.
class DreamSearchBar extends StatelessWidget {
  const DreamSearchBar({
    super.key,
    required this.query,
    required this.onQueryChanged,
    this.onFilterTap,
    this.filterActive = false,
  });

  final String query;
  final ValueChanged<String> onQueryChanged;
  final VoidCallback? onFilterTap;
  final bool filterActive;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            onChanged: onQueryChanged,
            decoration: const InputDecoration(
              hintText: AppStrings.searchDreams,
              prefixIcon: Icon(Icons.search),
              isDense: true,
            ),
          ),
        ),
        if (onFilterTap != null) ...[
          const SizedBox(width: AppConstants.spacingM),
          IconButton.filledTonal(
            onPressed: onFilterTap,
            style: IconButton.styleFrom(
              backgroundColor: filterActive
                  ? AppColors.primary.withValues(alpha: 0.25)
                  : AppColors.surfaceLighter,
              foregroundColor: filterActive
                  ? AppColors.primary
                  : AppColors.textSecondary,
            ),
            tooltip: AppStrings.filter,
            icon: Badge(
              isLabelVisible: filterActive,
              smallSize: 6,
              child: const Icon(Icons.tune, size: 20),
            ),
          ),
        ],
      ],
    );
  }
}
