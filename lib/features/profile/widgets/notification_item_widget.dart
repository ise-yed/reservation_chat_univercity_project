import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:reservation_chat_univercity_project/core/themes/app_colors.dart';
import 'package:reservation_chat_univercity_project/core/widgets/format_reminder_date.dart';
import 'package:reservation_chat_univercity_project/features/profile/service/model/profile_models.dart';

/// کارت نمایش یک اعلان در لیست اعلان‌ها
class NotificationsItemWidget extends StatelessWidget {
  final bool isActive;
  final NotificationDoc notificationdata;
  final VoidCallback? onTap;

  const NotificationsItemWidget({
    super.key,
    this.isActive = true,
    required this.notificationdata,
    this.onTap,
  });

  (Color, String) _resolveTypeStyle(String type, ColorScheme cs) {
    return switch (type) {
      'appointment_created' ||
      'appointment_rescheduled' ||
      'appointment_reminder' ||
      'reminder' => (const Color(0xFF2563EB), 'assets/icons/calendar.svg'),
      'appointment_confirmed' || 'appointment_completed' => (
        const Color(0xFF059669),
        'assets/icons/check-circle.svg',
      ),
      'appointment_cancelled' || 'appointment_no_show' => (
        const Color(0xFFDC2626),
        'assets/icons/warning.svg',
      ),
      'payment_success' ||
      'refund_success' => (const Color(0xFF10B981), 'assets/icons/cart.svg'),
      'payment_failed' => (const Color(0xFFE11D48), 'assets/icons/warning.svg'),
      'chat_message_received' ||
      'message' => (const Color(0xFF7C3AED), 'assets/icons/chat_2.svg'),
      'password_changed' || 'password_reset_requested' => (
        const Color(0xFFD97706),
        'assets/icons/lock.svg',
      ),
      'ticket' => (AppColors.yellow, 'assets/icons/description.svg'),
      _ => (cs.primary, 'assets/icons/notification.svg'),
    };
  }

  @override
  Widget build(BuildContext context) {
    final isUnread = !notificationdata.isRead;
    final dateInfo = formatReminderDateTime(
      notificationdata.createdAt.toIso8601String(),
    );
    final dateStr = dateInfo['date'] ?? '';
    final timeStr = dateInfo['time'] ?? '';
    final formattedTime = timeStr.isNotEmpty
        ? '$dateStr  •  $timeStr'
        : dateStr;

    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final (iconColor, iconPath) = _resolveTypeStyle(notificationdata.type, cs);

    final cardBg = isUnread ? cs.primary.withValues(alpha: 0.05) : cs.shadow;
    final border = isUnread
        ? Border.all(color: cs.primary.withValues(alpha: 0.25), width: 1)
        : null;

    return Container(
      margin: EdgeInsets.only(left: 20.w, right: 20.w, bottom: 12.h),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(20.r),
        border: border,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20.r),
        child: InkWell(
          borderRadius: BorderRadius.circular(20.r),
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 16.w),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 48.r,
                  width: 48.r,
                  decoration: BoxDecoration(
                    color: iconColor.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: SvgPicture.asset(
                      iconPath,
                      width: 22.r,
                      height: 22.r,
                      colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              notificationdata.effectiveTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: isUnread
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                fontSize: 14.5.sp,
                              ),
                            ),
                          ),
                          if (isUnread) ...[
                            SizedBox(width: 6.w),
                            Container(
                              width: 8.r,
                              height: 8.r,
                              decoration: BoxDecoration(
                                color: cs.primary,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ],
                        ],
                      ),
                      SizedBox(height: 6.h),
                      Text(
                        notificationdata.message,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontSize: 12.sp,
                          color: isUnread ? cs.onSurface : cs.onSurfaceVariant,
                          height: 1.4,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        formattedTime,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 11.sp,
                          color: cs.onSurfaceVariant.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
