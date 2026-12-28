import 'package:badges/badges.dart' as badges;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:reservation_chat_univercity_project/features/messaging/service/models/chat_models.dart';
import 'package:reservation_chat_univercity_project/features/messaging/widgets/chat_shared_widgets.dart';
import 'package:reservation_chat_univercity_project/features/profile/utils/format_chat_time_utils.dart';

/// ردیف نمایش یک مکالمه در صفحه فهرست مکالمات (Inbox)
class ChatConversationTile extends StatelessWidget {
  final ConversationModel conversation;
  final String myUserId;
  final VoidCallback onTap;

  const ChatConversationTile({
    super.key,
    required this.conversation,
    required this.myUserId,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final peer = conversation.getPeerUser(myUserId);
    final lastMsg = conversation.lastMessage;
    final lastTimeStr = lastMsg != null
        ? lastMsg.createdAt.toIso8601String()
        : conversation.updatedAt.toIso8601String();

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20.r),
      child: Container(
        decoration: BoxDecoration(
          color: cs.shadow,
          borderRadius: BorderRadius.circular(20.r),
        ),
        height: 92.h,
        padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 6.w),
        child: Row(
          children: [
            ChatAvatar(displayName: peer.displayName, radius: 28),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          peer.displayName,
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                          style: textTheme.headlineMedium?.copyWith(
                            fontSize: 14.sp,
                          ),
                        ),
                      ),
                      if (peer.isProvider)
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8.w,
                            vertical: 2.h,
                          ),
                          decoration: BoxDecoration(
                            color: cs.primary.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          child: Text(
                            'messaging.doctor_badge'.tr(),
                            style: TextStyle(
                              fontSize: 10.sp,
                              color: cs.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    lastMsg?.inboxPreviewText ??
                        'messaging.conversation_started'.tr(),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                    style: textTheme.bodyMedium?.copyWith(
                      fontSize: 12.5.sp,
                      fontStyle: lastMsg?.isDeleted == true
                          ? FontStyle.italic
                          : FontStyle.normal,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: 12.w),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (conversation.unreadCount > 0)
                  SizedBox(
                    height: 24.h,
                    width: 24.w,
                    child: badges.Badge(
                      showBadge: true,
                      badgeContent: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            '${conversation.unreadCount}',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 11.sp,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      badgeStyle: badges.BadgeStyle(
                        shape: badges.BadgeShape.circle,
                        badgeColor: cs.primary,
                        padding: EdgeInsets.zero,
                      ),
                      position: badges.BadgePosition.center(),
                    ),
                  )
                else if (lastMsg != null && lastMsg.isMine(myUserId))
                  SvgPicture.asset(
                    'assets/icons/seen.svg',
                    width: 18.w,
                    height: 18.h,
                    colorFilter: ColorFilter.mode(cs.primary, BlendMode.srcIn),
                  ),
                SizedBox(height: 8.h),
                Text(
                  formatChatTime(lastTimeStr),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
