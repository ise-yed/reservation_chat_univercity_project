import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:reservation_chat_univercity_project/core/themes/app_colors.dart';
import 'package:reservation_chat_univercity_project/features/appointments/service/model/appointment_models.dart';
import 'package:reservation_chat_univercity_project/features/appointments/widgets/appointment_shared_widgets.dart';

/// کارت نمایش یک نوبت (مشترک برای نمای بیمار و پزشک)
class AppointmentCard extends StatelessWidget {
  final AppointmentModel appointment;
  final bool isDoctorView;
  final bool isBusy;
  final Animation<double> pulseAnimation;
  final VoidCallback onOpenChat;
  final VoidCallback onRetryOnlinePayment;
  final VoidCallback onConfirmByDoctor;
  final VoidCallback onCancelTap;
  final VoidCallback onMarkInPersonPaid;
  final VoidCallback onCompleteVisitTap;

  const AppointmentCard({
    super.key,
    required this.appointment,
    required this.isDoctorView,
    required this.isBusy,
    required this.pulseAnimation,
    required this.onOpenChat,
    required this.onRetryOnlinePayment,
    required this.onConfirmByDoctor,
    required this.onCancelTap,
    required this.onMarkInPersonPaid,
    required this.onCompleteVisitTap,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final bool isOnline = appointment.visitMode == VisitModeType.onlineChat;

    final String counterpartName = isDoctorView
        ? appointment.customer.fullName
        : appointment.provider.displayName;
    final String counterpartSubtitle = isDoctorView
        ? '${'appointments.patient_label'.tr()} • ${appointment.offering.title}'
        : appointment.provider.specialtiesTitle;

    final bool isLiveOnlineSession =
        isOnline &&
        appointment.status == AppointmentStatusType.confirmed &&
        appointment.isCurrentlyInProgress;

    final bool canCancel =
        (appointment.status == AppointmentStatusType.confirmed ||
            appointment.status == AppointmentStatusType.pending) &&
        !appointment.hasStarted;

    final bool canDoctorComplete =
        isDoctorView &&
        isOnline &&
        appointment.status == AppointmentStatusType.confirmed &&
        appointment.hasStarted;

    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: isLiveOnlineSession
              ? AppColors.primary300
              : AppColors.text200Light,
          width: isLiveOnlineSession ? 1.5 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.text700Light.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isLiveOnlineSession) ...[
            _LiveSessionBanner(
              pulseAnimation: pulseAnimation,
              timeRangeText: appointment.timeRangeText,
            ),
            SizedBox(height: 12.h),
          ],
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    AppointmentCounterpartAvatar(name: counterpartName),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            counterpartName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.headlineMedium?.copyWith(
                              fontSize: 15.5.sp,
                              fontWeight: FontWeight.w700,
                              color: cs.onSurface,
                            ),
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            counterpartSubtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodySmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              AppointmentVisitModeBadge(visitMode: appointment.visitMode),
            ],
          ),
          SizedBox(height: 12.h),
          _AppointmentDetailsBox(appointment: appointment, isOnline: isOnline),
          SizedBox(height: 10.h),
          AppointmentStatusBanner(appointment: appointment),
          SizedBox(height: 12.h),
          _AppointmentCardActions(
            appointment: appointment,
            isDoctorView: isDoctorView,
            isOnline: isOnline,
            isBusy: isBusy,
            canCancel: canCancel,
            canDoctorComplete: canDoctorComplete,
            onOpenChat: onOpenChat,
            onRetryOnlinePayment: onRetryOnlinePayment,
            onConfirmByDoctor: onConfirmByDoctor,
            onCancelTap: onCancelTap,
            onMarkInPersonPaid: onMarkInPersonPaid,
            onCompleteVisitTap: onCompleteVisitTap,
          ),
        ],
      ),
    );
  }
}

class _LiveSessionBanner extends StatelessWidget {
  final Animation<double> pulseAnimation;
  final String timeRangeText;

  const _LiveSessionBanner({
    required this.pulseAnimation,
    required this.timeRangeText,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: AppColors.primary50,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              FadeTransition(
                opacity: pulseAnimation,
                child: Container(
                  width: 9.r,
                  height: 9.r,
                  decoration: const BoxDecoration(
                    color: AppColors.primary500,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              Text(
                'appointments.live_session_banner'.tr(),
                style: textTheme.labelMedium?.copyWith(
                  color: AppColors.primary500,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
            decoration: BoxDecoration(
              color: cs.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(6.r),
            ),
            child: Text(
              '${'appointments.live_now'.tr()} | $timeRangeText',
              style: textTheme.titleSmall?.copyWith(
                color: AppColors.primary500,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AppointmentDetailsBox extends StatelessWidget {
  final AppointmentModel appointment;
  final bool isOnline;

  const _AppointmentDetailsBox({
    required this.appointment,
    required this.isOnline,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.event_available_rounded,
                    size: 16.r,
                    color: isOnline
                        ? AppColors.primary500
                        : AppColors.secondary,
                  ),
                  SizedBox(width: 6.w),
                  Text(
                    appointment.jalaliDateText,
                    style: textTheme.bodySmall?.copyWith(
                      color: cs.onSurfaceVariant,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              Text(
                appointment.timeRangeText,
                style: textTheme.labelMedium?.copyWith(
                  color: cs.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.tag_rounded, size: 15.r, color: AppColors.outline),
                  SizedBox(width: 4.w),
                  Text(
                    '${'appointments.appointment_id_label'.tr()} ',
                    style: textTheme.bodySmall?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 6.w,
                      vertical: 1.5.h,
                    ),
                    decoration: BoxDecoration(
                      color: cs.surfaceContainer,
                      borderRadius: BorderRadius.circular(6.r),
                    ),
                    child: Text(
                      '#${appointment.shortId}',
                      style: textTheme.titleSmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              Text(
                appointment.priceFormatted,
                style: textTheme.titleSmall?.copyWith(
                  color: cs.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          if (!isOnline && appointment.clinicAddress != null) ...[
            Padding(
              padding: EdgeInsets.symmetric(vertical: 8.h),
              child: const Divider(height: 1, color: AppColors.text200Light),
            ),
            Row(
              children: [
                Icon(
                  Icons.location_on_rounded,
                  size: 16.r,
                  color: AppColors.primary500,
                ),
                SizedBox(width: 6.w),
                Expanded(
                  child: Text(
                    appointment.clinicAddress!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ],
          if (appointment.notes.isNotEmpty) ...[
            Padding(
              padding: EdgeInsets.symmetric(vertical: 8.h),
              child: const Divider(height: 1, color: AppColors.text200Light),
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.notes_rounded,
                  size: 16.r,
                  color: AppColors.secondary,
                ),
                SizedBox(width: 6.w),
                Expanded(
                  child: Text(
                    appointment.notes,
                    style: textTheme.bodySmall?.copyWith(
                      color: cs.onSurface,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ),
          ],
          if (appointment.cancelReason.isNotEmpty) ...[
            Padding(
              padding: EdgeInsets.symmetric(vertical: 8.h),
              child: const Divider(height: 1, color: AppColors.text200Light),
            ),
            Row(
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 16.r,
                  color: AppColors.statusCancelledFg,
                ),
                SizedBox(width: 6.w),
                Expanded(
                  child: Text(
                    '${'appointments.cancel_reason_prefix'.tr()} ${appointment.cancelReason}',
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.statusCancelledFg,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _AppointmentCardActions extends StatelessWidget {
  final AppointmentModel appointment;
  final bool isDoctorView;
  final bool isOnline;
  final bool isBusy;
  final bool canCancel;
  final bool canDoctorComplete;
  final VoidCallback onOpenChat;
  final VoidCallback onRetryOnlinePayment;
  final VoidCallback onConfirmByDoctor;
  final VoidCallback onCancelTap;
  final VoidCallback onMarkInPersonPaid;
  final VoidCallback onCompleteVisitTap;

  const _AppointmentCardActions({
    required this.appointment,
    required this.isDoctorView,
    required this.isOnline,
    required this.isBusy,
    required this.canCancel,
    required this.canDoctorComplete,
    required this.onOpenChat,
    required this.onRetryOnlinePayment,
    required this.onConfirmByDoctor,
    required this.onCancelTap,
    required this.onMarkInPersonPaid,
    required this.onCompleteVisitTap,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    if (appointment.status == AppointmentStatusType.cancelledByCustomer ||
        appointment.status == AppointmentStatusType.cancelledByProvider ||
        appointment.status == AppointmentStatusType.noShow) {
      return const SizedBox.shrink();
    }

    final bool canCustomerPayOnline =
        !isDoctorView &&
        appointment.status == AppointmentStatusType.pending &&
        appointment.payment != null &&
        appointment.payment!.method == PaymentMethodType.online &&
        (appointment.payment!.status == PaymentStatusType.pending ||
            appointment.payment!.status == PaymentStatusType.failed);

    final bool canDoctorConfirmPending =
        isDoctorView &&
        appointment.status == AppointmentStatusType.pending &&
        (appointment.payment == null ||
            appointment.payment!.method == PaymentMethodType.inPerson ||
            appointment.payment!.status == PaymentStatusType.paid);

    final bool canDoctorMarkInPersonPaid =
        isDoctorView &&
        appointment.payment != null &&
        appointment.payment!.method == PaymentMethodType.inPerson &&
        appointment.payment!.status == PaymentStatusType.pending &&
        (appointment.status == AppointmentStatusType.confirmed ||
            appointment.status == AppointmentStatusType.completed);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (canCustomerPayOnline) ...[
          SizedBox(
            height: 46.h,
            child: ElevatedButton.icon(
              onPressed: isBusy ? null : onRetryOnlinePayment,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary500,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              icon: Icon(Icons.payment_rounded, size: 18.r),
              label: Text('appointments.pay_online_btn'.tr()),
            ),
          ),
          SizedBox(height: 8.h),
        ],
        Row(
          children: [
            if (isOnline)
              Expanded(
                child: SizedBox(
                  height: 46.h,
                  child: ElevatedButton.icon(
                    onPressed: isBusy ? null : onOpenChat,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary500,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                    icon: Icon(Icons.chat_bubble_outline_rounded, size: 18.r),
                    label: Text(
                      isDoctorView
                          ? (appointment.status ==
                                    AppointmentStatusType.completed
                                ? 'appointments.enter_chat_prescription_btn'
                                      .tr()
                                : 'appointments.enter_chat_with_patient_btn'
                                      .tr())
                          : 'appointments.enter_chat_with_doctor_btn'.tr(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium?.copyWith(
                        fontSize: 13.sp,
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              )
            else if (canDoctorConfirmPending)
              Expanded(
                child: SizedBox(
                  height: 46.h,
                  child: OutlinedButton.icon(
                    onPressed: isBusy ? null : onConfirmByDoctor,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.secondary,
                      side: const BorderSide(
                        color: AppColors.secondary,
                        width: 1.2,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                    icon: Icon(Icons.check_circle_outline_rounded, size: 18.r),
                    label: Text(
                      'appointments.confirm_appointment_btn'.tr(),
                      style: textTheme.labelMedium?.copyWith(
                        color: Theme.of(context).canvasColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            if (canCancel) ...[
              if (isOnline || canDoctorConfirmPending) SizedBox(width: 8.w),
              Expanded(
                flex: (isOnline || canDoctorConfirmPending) ? 0 : 1,
                child: SizedBox(
                  height: 46.h,
                  child: TextButton.icon(
                    onPressed: isBusy ? null : onCancelTap,
                    style: TextButton.styleFrom(
                      backgroundColor: AppColors.statusCancelledBg,
                      foregroundColor: AppColors.statusCancelledFg,
                      padding: EdgeInsets.symmetric(horizontal: 14.w),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                    icon: Icon(Icons.close_rounded, size: 17.r),
                    label: Text(
                      'appointments.cancel_appointment_btn'.tr(),
                      style: textTheme.labelMedium?.copyWith(
                        color: AppColors.statusCancelledFg,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
        if (canDoctorMarkInPersonPaid) ...[
          SizedBox(height: 8.h),
          SizedBox(
            height: 44.h,
            child: OutlinedButton.icon(
              onPressed: isBusy ? null : onMarkInPersonPaid,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary500,
                side: const BorderSide(color: AppColors.primary500),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              icon: Icon(Icons.payments_outlined, size: 18.r),
              label: Text(
                'appointments.mark_in_person_paid_btn'.tr(),
                style: textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
        if (canDoctorComplete) ...[
          SizedBox(height: 8.h),
          SizedBox(
            height: 44.h,
            child: ElevatedButton.icon(
              onPressed: isBusy ? null : onCompleteVisitTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.tertiaryContainer,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              icon: Icon(Icons.task_alt_rounded, size: 18.r),
              label: Text(
                'appointments.complete_visit_btn'.tr(),
                style: textTheme.labelMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
