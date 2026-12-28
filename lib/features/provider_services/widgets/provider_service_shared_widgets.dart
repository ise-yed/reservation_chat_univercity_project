import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:reservation_chat_univercity_project/core/themes/app_colors.dart';
import 'package:reservation_chat_univercity_project/features/appointments/service/model/appointment_models.dart';
import 'package:reservation_chat_univercity_project/features/home/services/model/home_models.dart';

/// برچسب وضعیت کوچک و گرد مشترک در کارت‌های خدمات، ساعات کاری و مرخصی‌ها
class ProviderStatusChip extends StatelessWidget {
  final String label;
  final Color fgColor;
  final Color bgColor;
  final IconData? icon;

  const ProviderStatusChip({
    super.key,
    required this.label,
    required this.fgColor,
    required this.bgColor,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13.r, color: fgColor),
            SizedBox(width: 4.w),
          ],
          Text(
            label,
            style: textTheme.labelMedium?.copyWith(
              color: fgColor,
              fontWeight: FontWeight.w700,
              fontSize: 11.sp,
            ),
          ),
        ],
      ),
    );
  }
}

/// نوار تب‌بندی سه‌گانه صفحه «خدمات من» (خدمات، ساعات کاری، مرخصی‌ها)
class ProviderServicesSegmentedTabs extends StatelessWidget {
  final int selectedIndex;
  final int offeringsCount;
  final int workingHoursCount;
  final int timeOffsCount;
  final ValueChanged<int> onSelect;

  const ProviderServicesSegmentedTabs({
    super.key,
    required this.selectedIndex,
    required this.offeringsCount,
    required this.workingHoursCount,
    required this.timeOffsCount,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final items = [
      ('provider_services.offerings_title'.tr(), offeringsCount),
      ('provider_services.tab_working_hours'.tr(), workingHoursCount),
      ('provider_services.tab_time_offs'.tr(), timeOffsCount),
    ];
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final bool isFa = context.locale.languageCode == 'fa';

    return Container(
      padding: EdgeInsets.all(4.r),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Row(
        children: List.generate(items.length, (index) {
          final selected = index == selectedIndex;
          final (label, count) = items[index];
          final countText = isFa
              ? toPersianDigits(count.toString())
              : count.toString();

          return Expanded(
            child: GestureDetector(
              onTap: () {
                if (selected) return;
                HapticFeedback.selectionClick();
                onSelect(index);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 4.w),
                decoration: BoxDecoration(
                  color: selected ? AppColors.primary500 : Colors.transparent,
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: textTheme.labelMedium?.copyWith(
                        color: selected ? Colors.white : cs.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                        fontSize: 11.sp,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      '($countText)',
                      style: textTheme.labelSmall?.copyWith(
                        color: selected
                            ? Colors.white.withValues(alpha: 0.9)
                            : cs.onSurfaceVariant,
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

/// پیام اطلاع‌رسانی حالت فقط-خواندنی خدمات برای پزشکان زیرمجموعه کلینیک
class ProviderReadOnlyOfferingsNotice extends StatelessWidget {
  const ProviderReadOnlyOfferingsNotice({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: AppColors.primary50,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.primary200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            size: 18.r,
            color: AppColors.primary500,
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              'provider_services.readonly_offerings_notice'.tr(),
              style: textTheme.bodySmall?.copyWith(
                color: AppColors.primary700,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// نمای خالی زمانی که کاربر پزشک هنوز پروفایل پزشکی ثبت‌شده ندارد
class EmptyProviderProfileView extends StatelessWidget {
  final VoidCallback onRetry;

  const EmptyProviderProfileView({super.key, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.r),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64.r,
              height: 64.r,
              decoration: const BoxDecoration(
                color: AppColors.primary50,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.badge_outlined,
                size: 32.r,
                color: AppColors.primary500,
              ),
            ),
            SizedBox(height: 14.h),
            Text(
              'provider_services.empty_profile_title'.tr(),
              textAlign: TextAlign.center,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              'provider_services.empty_profile_desc'.tr(),
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
            ),
            SizedBox(height: 16.h),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: Text('provider_services.recheck_btn'.tr()),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary500,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// هدر هر بخش همراه با تعداد آیتم‌ها و دکمه افزودن اختیاری
class ProviderSectionHeaderRow extends StatelessWidget {
  final String title;
  final int count;
  final String? actionLabel;
  final VoidCallback? onAction;

  const ProviderSectionHeaderRow({
    super.key,
    required this.title,
    required this.count,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final bool isFa = context.locale.languageCode == 'fa';
    final countText = isFa
        ? toPersianDigits(count.toString())
        : count.toString();

    return Row(
      children: [
        Expanded(
          child: Row(
            children: [
              Text(
                title,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(width: 8.w),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                decoration: BoxDecoration(
                  color: AppColors.primary50,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Text(
                  countText,
                  style: textTheme.labelMedium?.copyWith(
                    color: AppColors.primary500,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (actionLabel != null && onAction != null)
          FilledButton.icon(
            onPressed: onAction,
            icon: Icon(Icons.add_rounded, size: 18.r),
            label: Text(actionLabel!),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary500,
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 0),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
              textStyle: textTheme.titleMedium?.copyWith(
                fontSize: 13.sp,
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
      ],
    );
  }
}

/// کارت حالت خالی برای هر تب
class ProviderSectionEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  const ProviderSectionEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 28.h),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Column(
        children: [
          Container(
            width: 56.r,
            height: 56.r,
            decoration: const BoxDecoration(
              color: AppColors.primary50,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 28.r, color: AppColors.primary500),
          ),
          SizedBox(height: 12.h),
          Text(
            title,
            textAlign: TextAlign.center,
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          SizedBox(height: 6.h),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
          ),
          if (actionLabel != null && onAction != null) ...[
            SizedBox(height: 16.h),
            FilledButton.icon(
              onPressed: onAction,
              icon: Icon(Icons.add_rounded, size: 18.r),
              label: Text(actionLabel!),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary500,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// کارت خلاصه کلینیک و دسترسی سریع به تنظیمات پایه زمان‌بندی
class ProviderProfileHeaderCard extends StatelessWidget {
  final ProviderProfileModel profile;
  final bool canManageOfferings;
  final VoidCallback onEditSettings;

  const ProviderProfileHeaderCard({
    super.key,
    required this.profile,
    required this.canManageOfferings,
    required this.onEditSettings,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final bool isFa = context.locale.languageCode == 'fa';
    final slotMinutesText = isFa
        ? toPersianDigits(profile.defaultSlotDurationMinutes.toString())
        : profile.defaultSlotDurationMinutes.toString();

    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: cs.outlineVariant),
        boxShadow: [
          BoxShadow(
            color: cs.shadow.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 42.r,
                height: 42.r,
                decoration: BoxDecoration(
                  color: AppColors.primary50,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(
                  Icons.local_hospital_rounded,
                  color: AppColors.primary500,
                  size: 22.r,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile.clinicDisplayTitle,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      profile.specialtiesTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onEditSettings,
                tooltip: 'provider_services.base_schedule_settings'.tr(),
                icon: Icon(
                  Icons.tune_rounded,
                  color: AppColors.primary500,
                  size: 22.r,
                ),
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.primary50,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Wrap(
            spacing: 8.w,
            runSpacing: 6.h,
            children: [
              ProviderStatusChip(
                label: 'provider_services.base_slot_duration'.tr(
                  namedArgs: {'minutes': slotMinutesText},
                ),
                fgColor: AppColors.primary500,
                bgColor: AppColors.primary50,
                icon: Icons.schedule_rounded,
              ),
              ProviderStatusChip(
                label: canManageOfferings
                    ? 'provider_services.full_offerings_access'.tr()
                    : 'provider_services.schedule_and_timeoff_access'.tr(),
                fgColor: canManageOfferings
                    ? AppColors.statusConfirmedFg
                    : cs.onSurfaceVariant,
                bgColor: canManageOfferings
                    ? AppColors.statusConfirmedBg
                    : cs.surfaceContainerLow,
                icon: canManageOfferings
                    ? Icons.verified_user_rounded
                    : Icons.event_available_rounded,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// نوار انتخاب کلینیک زمانی که پزشک عضو بیش از یک مرکز باشد
class ProviderProfileSwitcherBar extends StatelessWidget {
  final List<ProviderProfileModel> profiles;
  final String selectedProfileId;
  final ValueChanged<String> onSelect;

  const ProviderProfileSwitcherBar({
    super.key,
    required this.profiles,
    required this.selectedProfileId,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;

    return SizedBox(
      height: 40.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: profiles.length,
        separatorBuilder: (_, __) => SizedBox(width: 8.w),
        itemBuilder: (context, index) {
          final item = profiles[index];
          final selected = item.id == selectedProfileId;
          return ChoiceChip(
            selected: selected,
            onSelected: (_) => onSelect(item.id),
            label: Text(item.clinicDisplayTitle),
            labelStyle: textTheme.labelMedium?.copyWith(
              color: selected ? Colors.white : cs.onSurface,
              fontWeight: FontWeight.w700,
            ),
            selectedColor: AppColors.primary500,
            backgroundColor: cs.surfaceContainerLowest,
            side: BorderSide(
              color: selected ? AppColors.primary500 : cs.outlineVariant,
            ),
            showCheckmark: false,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.r),
            ),
          );
        },
      ),
    );
  }
}

/// هدر استاندارد باتم‌شیت‌های فرم
class ProviderSheetHeader extends StatelessWidget {
  final String title;
  final String? subtitle;

  const ProviderSheetHeader({super.key, required this.title, this.subtitle});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: 40.w,
            height: 4.h,
            decoration: BoxDecoration(
              color: cs.outlineVariant,
              borderRadius: BorderRadius.circular(4.r),
            ),
          ),
        ),
        SizedBox(height: 14.h),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: textTheme.titleLarge?.copyWith(fontSize: 18.sp),
                  ),
                  if (subtitle != null && subtitle!.isNotEmpty) ...[
                    SizedBox(height: 6.h),
                    Text(
                      subtitle!,
                      style: textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.close_rounded),
              color: cs.onSurfaceVariant,
            ),
          ],
        ),
      ],
    );
  }
}

/// بنر خطای درون‌فرمی برای نمایش خطاهای سرور داخل باتم‌شیت‌ها
class ProviderSheetErrorBanner extends StatelessWidget {
  final String message;

  const ProviderSheetErrorBanner({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: AppColors.statusCancelledBg,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: AppColors.statusCancelledFg.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.error_outline_rounded,
            size: 18.r,
            color: AppColors.statusCancelledFg,
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              message,
              style: textTheme.bodySmall?.copyWith(
                color: AppColors.statusCancelledFg,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// دکمه اصلی ارسال فرم همراه با وضعیت لودینگ
class ProviderPrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;

  const ProviderPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: isLoading ? null : onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.primary500,
        foregroundColor: Colors.white,
        minimumSize: Size.fromHeight(48.h),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.r),
        ),
      ),
      child: isLoading
          ? SizedBox(
              width: 20.r,
              height: 20.r,
              child: const CircularProgressIndicator(
                strokeWidth: 2.2,
                color: Colors.white,
              ),
            )
          : Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
    );
  }
}

/// نمایش باتم‌شیت استاندارد هماهنگ با طراحی اپلیکیشن
Future<T?> showProviderModalSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
}) {
  final cs = Theme.of(context).colorScheme;

  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    backgroundColor: cs.surfaceContainerLowest,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22.r)),
    ),
    builder: builder,
  );
}
