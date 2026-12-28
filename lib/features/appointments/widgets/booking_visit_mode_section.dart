import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:reservation_chat_univercity_project/core/themes/app_colors.dart';
import 'package:reservation_chat_univercity_project/features/appointments/service/model/appointment_models.dart';
import 'package:reservation_chat_univercity_project/features/home/services/model/home_models.dart';

/// بخش انتخاب شیوه ویزیت (در صورت وجود بیش از یک خدمت یا نمایش خدمت تکی)
class BookingVisitModeSection extends StatelessWidget {
  final List<OfferingModel> offerings;
  final OfferingModel? selectedOffering;
  final ValueChanged<OfferingModel> onSelectOffering;

  const BookingVisitModeSection({
    super.key,
    required this.offerings,
    required this.selectedOffering,
    required this.onSelectOffering,
  });

  @override
  Widget build(BuildContext context) {
    if (offerings.length == 1 && selectedOffering != null) {
      return _VisitModeCard(
        offering: selectedOffering!,
        isSelected: true,
        onTap: () {},
      );
    }

    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.medical_services_outlined,
              size: 20.r,
              color: AppColors.primary500,
            ),
            SizedBox(width: 6.w),
            Text(
              'booking.select_visit_mode'.tr(),
              style: textTheme.headlineMedium?.copyWith(
                fontSize: 16.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        SizedBox(height: 20.h),
        ...List.generate(offerings.length, (index) {
          final offering = offerings[index];
          final isSelected = selectedOffering?.id == offering.id;
          return Padding(
            padding: EdgeInsets.only(
              bottom: index < offerings.length - 1 ? 10.h : 0,
            ),
            child: _VisitModeCard(
              offering: offering,
              isSelected: isSelected,
              onTap: () {
                if (isSelected) return;
                HapticFeedback.selectionClick();
                onSelectOffering(offering);
              },
            ),
          );
        }),
      ],
    );
  }
}

class _VisitModeCard extends StatelessWidget {
  final OfferingModel offering;
  final bool isSelected;
  final VoidCallback onTap;

  const _VisitModeCard({
    required this.offering,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final bool isOnline = offering.visitMode == VisitModeType.onlineChat;
    final bool isFa = context.locale.languageCode == 'fa';
    final durationText = isFa
        ? toPersianDigits(offering.durationMinutes.toString())
        : offering.durationMinutes.toString();

    final IconData icon = isOnline
        ? Icons.forum_rounded
        : Icons.apartment_rounded;
    final Color activeColor = isOnline
        ? AppColors.secondary
        : AppColors.primary500;
    final Color activeBgTint = isOnline
        ? cs.surfaceContainer
        : cs.surfaceContainer;

    return Material(
      color: isSelected
          ? activeBgTint.withValues(alpha: 0.65)
          : cs.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(16.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(16.r),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.all(14.r),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(
              color: isSelected ? activeColor : AppColors.text200Light,
              width: isSelected ? 1.5 : 1.0,
            ),
          ),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 42.r,
                    height: 42.r,
                    decoration: BoxDecoration(
                      color: isSelected ? activeColor : cs.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      icon,
                      size: 22.r,
                      color: isSelected ? Colors.white : activeColor,
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          offering.title,
                          style: textTheme.headlineMedium?.copyWith(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w700,
                            color: cs.onSurface,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          offering.displaySubtitle,
                          style: textTheme.bodySmall?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Container(
                    width: 22.r,
                    height: 22.r,
                    decoration: BoxDecoration(
                      color: isSelected ? activeColor : cs.surfaceContainer,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: isSelected
                        ? Icon(
                            Icons.check_rounded,
                            size: 15.r,
                            color: Colors.white,
                          )
                        : null,
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                decoration: BoxDecoration(
                  color: cs.surfaceContainerLowest.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.schedule_rounded,
                          size: 16.r,
                          color: activeColor,
                        ),
                        SizedBox(width: 5.w),
                        Text(
                          'booking.visit_duration'.tr(
                            namedArgs: {'minutes': durationText},
                          ),
                          style: textTheme.titleSmall?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          offering.priceFormatted,
                          style: textTheme.headlineMedium?.copyWith(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w700,
                            color: activeColor,
                          ),
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          'toman'.tr(),
                          style: textTheme.titleSmall?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// باکس اطلاعات تکمیلی بر اساس نوع ویزیت (آدرس مطب یا راهنمای مشاوره آنلاین)
class BookingVisitModeContextBox extends StatelessWidget {
  final ProviderProfileModel provider;
  final OfferingModel offering;

  const BookingVisitModeContextBox({
    super.key,
    required this.provider,
    required this.offering,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;

    if (offering.visitMode == VisitModeType.inPerson) {
      return Container(
        padding: EdgeInsets.all(14.r),
        decoration: BoxDecoration(
          color: cs.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(color: AppColors.text200Light),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36.r,
              height: 36.r,
              decoration: BoxDecoration(
                color: AppColors.primary50,
                borderRadius: BorderRadius.circular(10.r),
              ),
              alignment: Alignment.center,
              child: Icon(
                Icons.location_on_rounded,
                size: 20.r,
                color: AppColors.primary500,
              ),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    provider.clinicDisplayTitle,
                    style: textTheme.titleMedium?.copyWith(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w700,
                      color: cs.onSurface,
                    ),
                  ),
                  SizedBox(height: 3.h),
                  Text(
                    provider.clinicAddressDisplay,
                    style: textTheme.bodySmall?.copyWith(
                      color: cs.onSurfaceVariant,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: cs.surfaceContainer,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: AppColors.onlineChatFg.withValues(alpha: 0.25),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36.r,
            height: 36.r,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10.r),
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.mic_none_rounded,
              size: 20.r,
              color: AppColors.onlineChatFg,
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'booking.online_visit_how_title'.tr(),
                  style: textTheme.titleMedium?.copyWith(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onlineChatFg,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  'booking.online_visit_how_desc'.tr(),
                  style: textTheme.bodySmall?.copyWith(
                    color: cs.onSurface,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
