import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:reservation_chat_univercity_project/core/themes/app_colors.dart';
import 'package:reservation_chat_univercity_project/features/provider_services/service/model/provider_services_models.dart';
import 'package:reservation_chat_univercity_project/features/provider_services/widgets/provider_service_shared_widgets.dart';

/// Card displaying a single provider time-off window.
class TimeOffCard extends StatelessWidget {
  final TimeOffModel timeOff;
  final bool isBusy;
  final ValueChanged<bool> onToggleActive;
  final VoidCallback onEdit;

  const TimeOffCard({
    super.key,
    required this.timeOff,
    required this.isBusy,
    required this.onToggleActive,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final active = timeOff.isActive;
    final (statusLabel, fgColor, bgColor) = _resolveStatusBadge(context);
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: active ? cs.surfaceContainerLowest : cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: timeOff.isOngoing
              ? AppColors.primary300
              : (active ? AppColors.text200Light : AppColors.outlineVariant),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 40.r,
                height: 40.r,
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(
                  Icons.event_busy_rounded,
                  size: 20.r,
                  color: fgColor,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  timeOff.jalaliRangeSummary,
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: active ? cs.onSurface : cs.onSurfaceVariant,
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              ProviderStatusChip(
                label: statusLabel,
                fgColor: fgColor,
                bgColor: bgColor,
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Text(
            timeOff.reason.trim().isNotEmpty
                ? 'provider_services.reason_label'.tr(
                    namedArgs: {'reason': timeOff.reason.trim()},
                  )
                : 'provider_services.no_reason_recorded'.tr(),
            style: textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
          ),
          SizedBox(height: 10.h),
          Row(
            children: [
              if (isBusy)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12.w),
                  child: SizedBox(
                    width: 18.r,
                    height: 18.r,
                    child: const CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.primary500,
                    ),
                  ),
                )
              else
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Switch.adaptive(
                      value: active,
                      onChanged: onToggleActive,
                      activeTrackColor: AppColors.primary500,
                    ),
                    Text(
                      active
                          ? 'provider_services.slot_blocked'.tr()
                          : 'appointments.tab_cancelled'.tr(),
                      style: textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              const Spacer(),
              OutlinedButton.icon(
                onPressed: isBusy ? null : onEdit,
                icon: Icon(Icons.edit_outlined, size: 16.r),
                label: Text('edit'.tr()),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary500,
                  side: const BorderSide(color: AppColors.primary200),
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 8.h,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  (String, Color, Color) _resolveStatusBadge(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    if (!timeOff.isActive) {
      return (
        'appointments.tab_cancelled'.tr(),
        AppColors.statusCancelledFg,
        AppColors.statusCancelledBg,
      );
    }
    if (timeOff.isOngoing) {
      return (
        'provider_services.status_ongoing'.tr(),
        AppColors.primary500,
        AppColors.primary50,
      );
    }
    if (timeOff.isEnded) {
      return (
        'provider_services.status_ended'.tr(),
        cs.onSurfaceVariant,
        cs.surfaceContainer,
      );
    }
    return (
      'appointments.tab_upcoming'.tr(),
      AppColors.statusConfirmedFg,
      AppColors.statusConfirmedBg,
    );
  }
}
