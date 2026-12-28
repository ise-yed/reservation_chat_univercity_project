import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:reservation_chat_univercity_project/features/messaging/widgets/chat_shared_widgets.dart';

enum ChatHeaderStatus { connected, typing, connecting, disconnected }

/// اپ‌بار اتاق چت (مشخصات طرف مقابل، وضعیت اتصال/تایپ و دکمه پایان ویزیت ویژه پزشک)
class ChatAppbarWidget extends StatelessWidget {
  final String title;
  final String? subtitleRole;
  final ChatHeaderStatus status;
  final bool canCompleteVisit;
  final bool isCompletingVisit;
  final VoidCallback? onCompleteVisit;
  final VoidCallback onBack;

  const ChatAppbarWidget({
    super.key,
    required this.title,
    this.subtitleRole,
    required this.status,
    this.canCompleteVisit = false,
    this.isCompletingVisit = false,
    this.onCompleteVisit,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      color: cs.shadow,
      height: 88.h,
      child: Row(
        children: [
          ChatBackButton(onTap: onBack),
          SizedBox(width: 12.w),
          ChatAvatar(displayName: title, radius: 24),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                  style: textTheme.headlineMedium?.copyWith(fontSize: 13.5.sp),
                ),
                SizedBox(height: 6.h),
                _buildStatusSubtitle(context),
              ],
            ),
          ),
          if (canCompleteVisit && onCompleteVisit != null) ...[
            SizedBox(width: 8.w),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: cs.errorContainer,
                foregroundColor: cs.onErrorContainer,
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
                elevation: 0,
              ),
              onPressed: isCompletingVisit
                  ? null
                  : () => _confirmCompleteVisit(context),
              icon: isCompletingVisit
                  ? SizedBox(
                      width: 14.w,
                      height: 14.w,
                      child: const CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(Icons.check_circle_outline, size: 16.sp),
              label: Text(
                'messaging.end_visit_btn'.tr(),
                style: TextStyle(
                  fontSize: 11.5.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatusSubtitle(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final baseStyle = Theme.of(context).textTheme.bodyMedium
        ?.copyWith(fontSize: 12.sp);

    return switch (status) {
      ChatHeaderStatus.typing => Text(
        'messaging.status_typing'.tr(),
        style: baseStyle?.copyWith(color: cs.primary),
      ),
      ChatHeaderStatus.connecting => Text(
        'messaging.status_connecting'.tr(),
        style: baseStyle?.copyWith(color: cs.primary),
      ),
      ChatHeaderStatus.disconnected => Text(
        'messaging.status_reconnecting'.tr(),
        style: baseStyle?.copyWith(color: cs.error),
      ),
      ChatHeaderStatus.connected => Text(
        subtitleRole ?? 'messaging.medical_chat'.tr(),
        style: baseStyle,
      ),
    };
  }

  void _confirmCompleteVisit(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('messaging.end_visit_dialog_title'.tr()),
        content: Text('messaging.end_visit_dialog_desc'.tr()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('cancel'.tr()),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              onCompleteVisit?.call();
            },
            child: Text('messaging.confirm_end_visit_btn'.tr()),
          ),
        ],
      ),
    );
  }
}
