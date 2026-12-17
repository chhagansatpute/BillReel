import 'package:flutter/material.dart';

import '../../../utils/AppColor.dart';
import '../../../utils/AppFont.dart';

/// Horizontal scrollable category filter chips.
class DashboardCategoryBar extends StatelessWidget {
  const DashboardCategoryBar({
    super.key,
    required this.categories,
    required this.selectedCategory,
    required this.onSelectCategory,
  });

  final List<String> categories;
  final String selectedCategory;
  final ValueChanged<String> onSelectCategory;

  @override
  Widget build(BuildContext context) {
    final barHeight = AppFont.sp(context, 38).clamp(34.0, 44.0);

    return SizedBox(
      height: barHeight,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final category = categories[index];
          final isSelected = category == selectedCategory;

          return Material(
            color: isSelected ? AppColor.primary : Colors.white,
            shape: StadiumBorder(
              side: BorderSide(
                color: isSelected ? AppColor.primary : AppColor.line,
              ),
            ),
            child: InkWell(
              key: Key('dashboard_category_$category'),
              onTap: () => onSelectCategory(category),
              customBorder: const StadiumBorder(),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: AppFont.sp(context, 16),
                ),
                child: Center(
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
            ),
          );
        },
      ),
    );
  }
}
