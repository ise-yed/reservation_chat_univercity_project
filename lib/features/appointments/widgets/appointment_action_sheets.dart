import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:reservation_chat_univercity_project/core/themes/app_colors.dart';
import 'package:reservation_chat_univercity_project/features/appointments/service/model/appointment_models.dart';

/// نمایش باتم‌شیت لغو نوبت؛ در صورت تأیید، متن علت لغو (حتی خالی) برگردانده می‌شود و در انصراف null است.
Future<String?> showCancelAppointmentSheet({
  required BuildContext context,
  required AppointmentModel appointment,
  required String counterpartName,
}) {
  final cs = Theme.of(context).colorScheme;
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: cs.surfaceContainerLowest,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
    ),
    builder: (_) => CancelAppointmentSheet(
      appointment: appointment,
      counterpartName: counterpartName,
    ),
  );
}

class CancelAppointmentSheet extends StatefulWidget {
  final AppointmentModel appointment;
  final String counterpartName;

  const CancelAppointmentSheet({
    super.key,
    required this.appointment,
    required this.counterpartName,
  });

  @override
  State<CancelAppointmentSheet> createState() => _CancelAppointmentSheetState();
}

class _CancelAppointmentSheetState extends State<CancelAppointmentSheet> {
  final TextEditingController _reasonController = TextEditingController();

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: EdgeInsets.only(
        left: 20.w,
        right: 20.w,
        top: 20.h,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20.h,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'appointments.cancel_dialog_title'.tr(
              namedArgs: {'id': widget.appointment.shortId},
            ),
            style: textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'appointments.cancel_dialog_desc'.tr(
              namedArgs: {
                'name': widget.counterpartName,
                'date': widget.appointment.jalaliDateText,
              },
            ),
            style: textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
          ),
          SizedBox(height: 12.h),
          TextField(
            controller: _reasonController,
            maxLines: 2,
            decoration: InputDecoration(
              hintText: 'appointments.cancel_reason_hint'.tr(),
            ),
          ),
          SizedBox(height: 16.h),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    minimumSize: Size.fromHeight(46.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  child: Text('cancel'.tr()),
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: ElevatedButton(
                  onPressed: () =>
                      Navigator.pop(context, _reasonController.text.trim()),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.statusCancelledFg,
                    foregroundColor: Colors.white,
                    minimumSize: Size.fromHeight(46.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  child: Text('appointments.confirm_cancel_btn'.tr()),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// دیالوگ تأیید خاتمه ویزیت آنلاین توسط پزشک
Future<bool> showCompleteVisitConfirmationDialog({
  required BuildContext context,
  required String counterpartName,
}) async {
  final cs = Theme.of(context).colorScheme;
  final textTheme = Theme.of(context).textTheme;

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) {
      return AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        title: Text(
          'appointments.complete_dialog_title'.tr(),
          style: textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          'appointments.complete_dialog_desc'.tr(
            namedArgs: {'name': counterpartName},
          ),
          style: textTheme.bodyMedium?.copyWith(
            color: cs.onSurfaceVariant,
            height: 1.6,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('cancel'.tr()),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary500,
              foregroundColor: Colors.white,
            ),
            child: Text('appointments.confirm_complete_btn'.tr()),
          ),
        ],
      );
    },
  );

  return confirmed == true;
}
