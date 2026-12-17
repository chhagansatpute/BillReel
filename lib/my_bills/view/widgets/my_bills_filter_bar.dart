import 'package:flutter/material.dart';

import '../../../utils/AppColor.dart';
import '../../../utils/AppFont.dart';
import '../../model/my_bills_model.dart';

/// Horizontal scrollable filter chips (`All`, `Approved`, `Pending`, `Rejected`).
class MyBillsFilterBar extends StatelessWidget {
  const MyBillsFilterBar({
    super.key,
    required this.selectedFilter,
    required this.onSelectFilter,
  });

  final BillFilter selectedFilter;
  final ValueChanged<BillFilter> onSelectFilter;

  String _label(BillFilter filter) => switch (filter) {
    BillFilter.all => 'All',
    BillFilter.approved => 'Approved',
    BillFilter.pending => 'Pending',
    BillFilter.rejected => 'Rejected',
  };

  @override
  Widget build(BuildContext context) {
    final barHeight = AppFont.sp(context, 38).clamp(34.0, 44.0);

    return SizedBox(
      height: barHeight,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: BillFilter.values.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final filter = BillFilter.values[index];
          final isSelected = filter == selectedFilter;

          return Material(
            color: isSelected ? AppColor.primary : Colors.white,
            shape: StadiumBorder(
              side: BorderSide(
                color: isSelected ? AppColor.primary : AppColor.line,
              ),
            ),
            child: InkWell(
              key: Key('bills_filter_${filter.name}'),
              onTap: () => onSelectFilter(filter),
              customBorder: const StadiumBorder(),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: AppFont.sp(context, 16),
                ),
                child: Center(
                  child: Text(
                    _label(filter),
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
