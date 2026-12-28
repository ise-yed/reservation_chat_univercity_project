import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:reservation_chat_univercity_project/core/themes/app_colors.dart';
import 'package:reservation_chat_univercity_project/features/appointments/service/model/appointment_models.dart';

enum AppointmentFilterTab { upcoming, completed, cancelled }

/// نوار تب‌بندی وضعیت نوبت‌ها (پیش‌رو، تکمیل‌شده، لغوشده)
class AppointmentStatusTabs extends StatelessWidget {
  final AppointmentFilterTab currentTab;
  final int upcomingCount;
  final int completedCount;
  final int cancelledCount;
  final ValueChanged<AppointmentFilterTab> onTabChanged;

  const AppointmentStatusTabs({
    super.key,
    required this.currentTab,
    required this.upcomingCount,
    required this.completedCount,
    required this.cancelledCount,
    required this.onTabChanged,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: EdgeInsets.all(6.r),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        children: [
          _TabButton(
            label: 'appointments.tab_upcoming'.tr(),
            count: upcomingCount,
            isSelected: currentTab == AppointmentFilterTab.upcoming,
            onTap: () => onTabChanged(AppointmentFilterTab.upcoming),
          ),
          SizedBox(width: 4.w),
          _TabButton(
            label: 'appointments.tab_completed'.tr(),
            count: completedCount,
            isSelected: currentTab == AppointmentFilterTab.completed,
            onTap: () => onTabChanged(AppointmentFilterTab.completed),
          ),
          SizedBox(width: 4.w),
          _TabButton(
            label: 'appointments.tab_cancelled'.tr(),
            count: cancelledCount,
            isSelected: currentTab == AppointmentFilterTab.cancelled,
            onTap: () => onTabChanged(AppointmentFilterTab.cancelled),
          ),
        ],
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  final String label;
  final int count;
  final bool isSelected;
  final VoidCallback onTap;

  const _TabButton({
    required this.label,
    required this.count,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final bool isFa = context.locale.languageCode == 'fa';

    return Expanded(
      child: GestureDetector(
        onTap: () {
          if (isSelected) return;
          HapticFeedback.selectionClick();
          onTap();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.symmetric(vertical: 9.h, horizontal: 6.w),
          decoration: BoxDecoration(
            color: isSelected ? cs.surfaceContainerLowest : Colors.transparent,
            borderRadius: BorderRadius.circular(12.r),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: AppColors.text700Light.withValues(alpha: 0.05),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelMedium?.copyWith(
                    color: isSelected
                        ? AppColors.primary500
                        : cs.onSurfaceVariant,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
              if (count > 0) ...[
                SizedBox(width: 5.w),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 6.w,
                    vertical: 1.5.h,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary500
                        : cs.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(50.r),
                  ),
                  child: Text(
                    isFa ? toPersianDigits(count.toString()) : count.toString(),
                    style: TextStyle(
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w700,
                      color: isSelected ? Colors.white : cs.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
