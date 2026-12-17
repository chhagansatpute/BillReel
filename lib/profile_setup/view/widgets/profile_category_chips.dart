import 'package:flutter/material.dart';

import '../../../utils/AppColor.dart';
import '../../../utils/AppFont.dart';

/// Multi-select shopping interest chips with validation error feedback.
class ProfileCategoryChips extends StatelessWidget {
  const ProfileCategoryChips({
    super.key,
    required this.label,
    required this.categories,
    required this.selectedCategories,
    required this.errorMessage,
    required this.onToggleCategory,
  });

  final String label;
  final List<String> categories;
  final Set<String> selectedCategories;
  final String? errorMessage;
  final ValueChanged<String> onToggleCategory;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppFont.caption(
            context,
            color: AppColor.ink,
            fontWeight: FontWeight.w600,
          ).copyWith(fontSize: AppFont.sp(context, 13)),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 10,
          children: categories
              .map((category) {
                final isSelected = selectedCategories.contains(category);
                return Material(
                  color: isSelected ? AppColor.primary : Colors.white,
                  shape: StadiumBorder(
                    side: BorderSide(
                      color: isSelected
                          ? AppColor.primary
                          : (errorMessage != null
                                ? AppColor.danger
                                : AppColor.line),
                    ),
                  ),
                  child: InkWell(
                    key: Key('category_chip_$category'),
                    onTap: () => onToggleCategory(category),
                    customBorder: const StadiumBorder(),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: AppFont.sp(context, 16),
                        vertical: AppFont.sp(context, 9),
                      ),
                      child: Text(
                        category,
                        style: AppFont.caption(
                          context,
                          color: isSelected ? Colors.white : AppColor.ink,
                          fontWeight: FontWeight.w600,
                        ).copyWith(fontSize: AppFont.sp(context, 13)),
                      ),
                    ),
                  ),
                );
              })
              .toList(growable: false),
        ),
        if (errorMessage != null) ...[
          const SizedBox(height: 8),
          Text(
            errorMessage!,
            style: AppFont.caption(
              context,
              color: AppColor.danger,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ],
    );
  }
}
