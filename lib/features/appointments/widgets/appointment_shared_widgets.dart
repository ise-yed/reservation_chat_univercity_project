import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart' as ui;
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:reservation_chat_univercity_project/core/themes/app_colors.dart';
import 'package:reservation_chat_univercity_project/features/appointments/service/model/appointment_models.dart';

/// دکمه بازگشت استاندارد برای اپ‌بار صفحات نوبت‌دهی
class AppointmentAppBarBackButton extends StatelessWidget {
  final VoidCallback? onTap;

  const AppointmentAppBarBackButton({super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    final bool isRTL = Directionality.of(context) == ui.TextDirection.rtl;
    final cs = Theme.of(context).colorScheme;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap ?? () => Navigator.pop(context),
      child: RotatedBox(
        quarterTurns: isRTL ? 0 : 2,
        child: SvgPicture.asset(
          'assets/icons/arrow-right.svg',
          width: 24.w,
          height: 24.h,
          colorFilter: ColorFilter.mode(cs.onSurface, BlendMode.srcIn),
        ),
      ),
    );
  }
}

/// آواتار حرف اول نام پزشک یا بیمار در کارت نوبت
class AppointmentCounterpartAvatar extends StatelessWidget {
  final String name;

  const AppointmentCounterpartAvatar({super.key, required this.name});

  @override
  Widget build(BuildContext context) {
    final String initial = name.trim().isNotEmpty
        ? name.trim().substring(0, 1)
        : 'appointments.default_avatar_initial'.tr();

    return Container(
      width: 48.r,
      height: 48.r,
      decoration: BoxDecoration(
        color: AppColors.secondaryFixed,
        borderRadius: BorderRadius.circular(12.r),
      ),
      alignment: Alignment.center,
      child: Text(
        initial,
        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
          color: AppColors.onSecondaryContainer,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// بج نوع ویزیت (چت آنلاین یا حضوری)
class AppointmentVisitModeBadge extends StatelessWidget {
  final VisitModeType visitMode;

  const AppointmentVisitModeBadge({super.key, required this.visitMode});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final bool isOnline = visitMode == VisitModeType.onlineChat;

    final Color bgColor = isOnline
        ? AppColors.statusConfirmedBg
        : AppColors.statusPendingApprovalBg;
    final Color fgColor = isOnline
        ? AppColors.statusConfirmedFg
        : AppColors.statusPendingApprovalFg;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(50.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isOnline ? Icons.forum_rounded : Icons.apartment_rounded,
            size: 14.r,
            color: fgColor,
          ),
          SizedBox(width: 4.w),
          Text(
            isOnline
                ? 'appointments.mode_online_chat'.tr()
                : 'appointments.mode_in_person'.tr(),
            style: textTheme.titleSmall?.copyWith(
              color: fgColor,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// بنر وضعیت نوبت در پایین جزئیات کارت
class AppointmentStatusBanner extends StatelessWidget {
  final AppointmentModel appointment;

  const AppointmentStatusBanner({super.key, required this.appointment});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;

    late final Color bgColor;
    late final Color fgColor;
    late final IconData icon;
    late final String statusText;

    final awaitingOnlinePayment =
        appointment.status == AppointmentStatusType.pending &&
        appointment.payment != null &&
        appointment.payment!.method == PaymentMethodType.online &&
        appointment.payment!.status != PaymentStatusType.paid;

    switch (appointment.status) {
      case AppointmentStatusType.pending:
        bgColor = AppColors.statusPendingPaymentBg;
        fgColor = AppColors.statusPendingPaymentFg;
        icon = Icons.hourglass_top_rounded;
        statusText = awaitingOnlinePayment
            ? 'appointments.status_awaiting_online_payment'.tr()
            : 'appointments.status_awaiting_doctor_approval'.tr();
        break;
      case AppointmentStatusType.confirmed:
        bgColor = cs.surfaceContainer;
        fgColor = Theme.of(context).canvasColor;
        icon = Icons.verified_rounded;
        statusText = appointment.visitMode == VisitModeType.onlineChat
            ? (appointment.isCurrentlyInProgress
                  ? 'appointments.status_confirmed_online_open'.tr()
                  : 'appointments.status_confirmed_online_scheduled'.tr())
            : 'appointments.status_confirmed_in_person'.tr();
        break;
      case AppointmentStatusType.completed:
        bgColor = AppColors.statusCompletedBg;
        fgColor = AppColors.statusCompletedFg;
        icon = Icons.task_alt_rounded;
        statusText = 'appointments.status_completed'.tr();
        break;
      case AppointmentStatusType.cancelledByCustomer:
        bgColor = AppColors.statusCancelledBg;
        fgColor = AppColors.statusCancelledFg;
        icon = Icons.cancel_outlined;
        statusText = 'appointments.status_cancelled_by_customer'.tr();
        break;
      case AppointmentStatusType.cancelledByProvider:
        bgColor = AppColors.statusCancelledBg;
        fgColor = AppColors.statusCancelledFg;
        icon = Icons.cancel_outlined;
        statusText = 'appointments.status_cancelled_by_provider'.tr();
        break;
      case AppointmentStatusType.noShow:
        bgColor = AppColors.statusCancelledBg;
        fgColor = AppColors.statusCancelledFg;
        icon = Icons.person_off_outlined;
        statusText = 'appointments.status_no_show'.tr();
        break;
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Row(
        children: [
          Icon(icon, size: 17.r, color: fgColor),
          SizedBox(width: 6.w),
          Expanded(
            child: Text(
              statusText,
              style: textTheme.titleSmall?.copyWith(
                color: fgColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// حالت خالی لیست نوبت‌ها
class AppointmentEmptyStateCard extends StatelessWidget {
  const AppointmentEmptyStateCard({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: EdgeInsets.symmetric(vertical: 48.h, horizontal: 24.w),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.text200Light),
      ),
      child: Column(
        children: [
          Container(
            width: 64.r,
            height: 64.r,
            decoration: BoxDecoration(
              color: cs.surfaceContainerLow,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.event_busy_rounded,
              size: 32.r,
              color: AppColors.outline,
            ),
          ),
          SizedBox(height: 12.h),
          Text(
            'appointments.empty_title'.tr(),
            style: textTheme.headlineMedium?.copyWith(
              fontSize: 15.5.sp,
              fontWeight: FontWeight.w700,
              color: cs.onSurface,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            'appointments.empty_desc'.tr(),
            textAlign: TextAlign.center,
            style: textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
