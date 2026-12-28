import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:reservation_chat_univercity_project/core/themes/app_colors.dart';
import 'package:reservation_chat_univercity_project/features/home/services/model/home_models.dart';
import 'package:reservation_chat_univercity_project/features/home/widgets/home_shared_widgets.dart';

/// گرید دسته‌بندی تخصص‌های پزشکی در صفحه خانه
class HomeSpecialtiesSection extends StatelessWidget {
  final List<CategoryModel> categories;
  final ValueChanged<CategoryModel> onSpecialtyTap;

  const HomeSpecialtiesSection({
    super.key,
    required this.categories,
    required this.onSpecialtyTap,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: EdgeInsets.only(top: 16.h),
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: HomeSectionHeader(title: 'home.specialties_title'.tr()),
          ),
          if (categories.isEmpty)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              child: Text(
                'home.no_specialties'.tr(),
                style: textTheme.bodySmall?.copyWith(color: AppColors.outline),
              ),
            )
          else
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
              child: GridView.builder(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: categories.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 10.w,
                  mainAxisSpacing: 20.h,
                  childAspectRatio: 0.88,
                ),
                itemBuilder: (context, index) {
                  final item = categories[index];
                  final Color accentColor = index.isEven
                      ? AppColors.primary500
                      : AppColors.secondary;

                  return _SpecialtyTile(
                    category: item,
                    accentColor: accentColor,
                    onTap: () => onSpecialtyTap(item),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _SpecialtyTile extends StatelessWidget {
  final CategoryModel category;
  final Color accentColor;
  final VoidCallback onTap;

  const _SpecialtyTile({
    required this.category,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: cs.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(16.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(16.r),
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.all(8.r),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: cs.outlineVariant, width: 1),
            boxShadow: [
              BoxShadow(
                color: cs.shadow.withValues(alpha: 0.06),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 46.r,
                height: 46.r,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                alignment: Alignment.center,
                child: Icon(
                  category.resolvedIcon,
                  size: 26.r,
                  color: accentColor,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                category.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: textTheme.labelMedium?.copyWith(
                  color: cs.onSurface,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
