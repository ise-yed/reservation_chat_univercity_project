import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// نوار افقی فیلتر برچسب‌های بلاگ
class BlogTagsFilter extends StatelessWidget {
  final List<String> tags;
  final String? selectedTag;
  final ValueChanged<String?> onTagSelected;

  const BlogTagsFilter({
    super.key,
    required this.tags,
    required this.selectedTag,
    required this.onTagSelected,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    // اندیس ۰ معادل «همه» (تگ null) است
    final totalCount = tags.length + 1;

    return SizedBox(
      height: 38.h,
      width: double.infinity,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        itemCount: totalCount,
        separatorBuilder: (_, __) => SizedBox(width: 8.w),
        itemBuilder: (context, index) {
          final String? tagValue = index == 0 ? null : tags[index - 1];
          final String label = index == 0 ? 'all'.tr() : tags[index - 1];
          final bool isSelected = selectedTag == tagValue;

          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              if (isSelected) return;
              HapticFeedback.selectionClick();
              onTagSelected(tagValue);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              alignment: Alignment.center,
              padding: EdgeInsets.symmetric(horizontal: 18.w),
              decoration: BoxDecoration(
                color: isSelected ? cs.primary : cs.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(50.r),
                border: Border.all(
                  color: isSelected ? cs.primary : cs.outline,
                  width: 1,
                ),
              ),
              child: Text(
                label,
                style: textTheme.labelMedium?.copyWith(
                  color: isSelected ? cs.onPrimary : cs.onSurfaceVariant,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
