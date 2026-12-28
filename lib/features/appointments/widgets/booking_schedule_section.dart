import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:reservation_chat_univercity_project/core/themes/app_colors.dart';
import 'package:reservation_chat_univercity_project/features/appointments/service/model/appointment_models.dart';

/// تقویم شمسی افقی برای انتخاب تاریخ رزرو
class BookingCalendarSection extends StatelessWidget {
  final List<BookingJalaliDay> days;
  final int selectedDateIndex;
  final ValueChanged<int> onSelectDateIndex;

  const BookingCalendarSection({
    super.key,
    required this.days,
    required this.selectedDateIndex,
    required this.onSelectDateIndex,
  });

  String _resolveDayTopLabel(BookingJalaliDay day) {
    if (day.dayOffset == 0) return 'today'.tr();
    if (day.dayOffset == 1) return 'tomorrow'.tr();
    if (day.dayOffset == 2) return 'day_after_tomorrow'.tr();
    return day.monthName;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final activeDay = days[selectedDateIndex];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(
                  Icons.calendar_month_rounded,
                  size: 20.r,
                  color: AppColors.primary500,
                ),
                SizedBox(width: 6.w),
                Text(
                  'booking.select_date'.tr(),
                  style: textTheme.headlineMedium?.copyWith(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: cs.surfaceContainer,
                borderRadius: BorderRadius.circular(50.r),
              ),
              child: Text(
                activeDay.monthYearTitle,
                style: textTheme.labelMedium?.copyWith(
                  color: cs.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 20.h),
        SizedBox(
          height: 94.h,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: days.length,
            separatorBuilder: (_, __) => SizedBox(width: 10.w),
            itemBuilder: (context, index) {
              final day = days[index];
              final bool isSelected = selectedDateIndex == index;

              return GestureDetector(
                onTap: () {
                  if (isSelected) return;
                  HapticFeedback.selectionClick();
                  onSelectDateIndex(index);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 76.w,
                  padding: EdgeInsets.symmetric(vertical: 10.h),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary500
                        : cs.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primary500
                          : AppColors.text200Light,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: AppColors.primary500.withValues(
                                alpha: 0.25,
                              ),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ]
                        : null,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _resolveDayTopLabel(day),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleSmall?.copyWith(
                          fontSize: 10.5.sp,
                          color: isSelected
                              ? Colors.white.withValues(alpha: 0.9)
                              : cs.onSurfaceVariant,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        day.dayNumber,
                        style: textTheme.bodyLarge?.copyWith(
                          fontSize: 22.sp,
                          fontWeight: FontWeight.w700,
                          height: 1.2,
                          color: isSelected ? Colors.white : cs.onSurface,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        day.weekDayName,
                        style: textTheme.titleSmall?.copyWith(
                          fontSize: 11.sp,
                          color: isSelected
                              ? Colors.white.withValues(alpha: 0.9)
                              : cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// شبکه ساعت‌های آزاد روز انتخاب‌شده
class BookingTimeSlotsSection extends StatelessWidget {
  final BookingJalaliDay activeDay;
  final bool isLoading;
  final String? errorMessage;
  final List<AvailableSlotModel> slots;
  final String? selectedSlotStartAt;
  final ValueChanged<AvailableSlotModel> onSelectSlot;
  final VoidCallback onRetry;

  const BookingTimeSlotsSection({
    super.key,
    required this.activeDay,
    required this.isLoading,
    required this.errorMessage,
    required this.slots,
    required this.selectedSlotStartAt,
    required this.onSelectSlot,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final bool isFa = context.locale.languageCode == 'fa';
    final slotsCountText = isFa
        ? toPersianDigits(slots.length.toString())
        : slots.length.toString();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(
                  Icons.timer_outlined,
                  size: 20.r,
                  color: AppColors.primary500,
                ),
                SizedBox(width: 6.w),
                Text(
                  'booking.available_times'.tr(),
                  style: textTheme.headlineMedium?.copyWith(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            Text(
              activeDay.fullDisplayTitle,
              style: textTheme.titleSmall?.copyWith(color: cs.onSurfaceVariant),
            ),
          ],
        ),
        SizedBox(height: 20.h),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
          decoration: BoxDecoration(
            color: cs.surfaceContainerLow,
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.wb_twilight_rounded,
                    size: 17.r,
                    color: AppColors.primary500,
                  ),
                  SizedBox(width: 6.w),
                  Text(
                    'booking.available_slots_for_day'.tr(),
                    style: textTheme.labelMedium?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              Text(
                'booking.free_slots_count'.tr(
                  namedArgs: {'count': slotsCountText},
                ),
                style: textTheme.titleSmall?.copyWith(
                  color: AppColors.primary500,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 12.h),
        if (isLoading)
          Padding(
            padding: EdgeInsets.symmetric(vertical: 28.h),
            child: const Center(child: CircularProgressIndicator()),
          )
        else if (errorMessage != null)
          Container(
            padding: EdgeInsets.all(16.r),
            decoration: BoxDecoration(
              color: cs.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: AppColors.text200Light),
            ),
            child: Column(
              children: [
                Text(
                  errorMessage!,
                  textAlign: TextAlign.center,
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.statusCancelledFg,
                  ),
                ),
                SizedBox(height: 8.h),
                TextButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh_rounded),
                  label: Text('retry'.tr()),
                ),
              ],
            ),
          )
        else if (slots.isEmpty)
          Container(
            padding: EdgeInsets.symmetric(vertical: 28.h, horizontal: 16.w),
            decoration: BoxDecoration(
              color: cs.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(color: AppColors.text200Light),
            ),
            alignment: Alignment.center,
            child: Column(
              children: [
                Icon(
                  Icons.event_busy_rounded,
                  size: 28.r,
                  color: AppColors.outline,
                ),
                SizedBox(height: 8.h),
                Text(
                  'booking.no_slots_for_date'.tr(),
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium?.copyWith(
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: slots.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 10.w,
              mainAxisSpacing: 10.h,
              childAspectRatio: 1.85,
            ),
            itemBuilder: (context, index) {
              final slot = slots[index];
              final bool isSelected = selectedSlotStartAt == slot.rawStartAt;

              return Material(
                color: isSelected
                    ? AppColors.primary500
                    : cs.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(12.r),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12.r),
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onSelectSlot(slot);
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.primary100
                            : AppColors.text200Light,
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              slot.timeLabel,
                              style: textTheme.titleMedium?.copyWith(
                                fontSize: 14.5.sp,
                                fontWeight: FontWeight.w700,
                                color: isSelected ? Colors.white : cs.onSurface,
                              ),
                            ),
                            if (isSelected) ...[
                              SizedBox(width: 4.w),
                              Icon(
                                Icons.check_circle_rounded,
                                size: 14.r,
                                color: Colors.white,
                              ),
                            ],
                          ],
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          isSelected
                              ? 'booking.slot_selected'.tr()
                              : 'booking.slot_available'.tr(),
                          style: TextStyle(
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w600,
                            color: isSelected
                                ? Colors.white.withValues(alpha: 0.9)
                                : AppColors.green,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}

/// فیلد یادداشت اختیاری بیمار برای پزشک
class BookingPatientNotesField extends StatelessWidget {
  final TextEditingController controller;

  const BookingPatientNotesField({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'booking.patient_notes_label'.tr(),
          style: textTheme.titleMedium?.copyWith(
            fontSize: 13.5.sp,
            color: cs.onSurface,
          ),
        ),
        SizedBox(height: 8.h),
        TextField(
          controller: controller,
          maxLines: 2,
          style: textTheme.bodyMedium?.copyWith(color: cs.onSurface),
          decoration: InputDecoration(
            hintText: 'booking.patient_notes_hint'.tr(),
          ),
        ),
      ],
    );
  }
}
