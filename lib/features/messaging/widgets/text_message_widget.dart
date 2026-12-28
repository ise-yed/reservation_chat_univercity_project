import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:reservation_chat_univercity_project/core/themes/app_colors.dart';
import 'package:reservation_chat_univercity_project/features/messaging/widgets/chat_shared_widgets.dart';

/// حباب پیام متنی
class TextMessageWidget extends StatelessWidget {
  final bool seen;
  final String messageText;
  final bool isMine;
  final String time;

  const TextMessageWidget({
    super.key,
    required this.isMine,
    required this.messageText,
    required this.time,
    this.seen = false,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: isMine
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Container(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(18.r),
              topRight: Radius.circular(isMine ? 5.r : 18.r),
              bottomRight: Radius.circular(18.r),
              bottomLeft: Radius.circular(isMine ? 18.r : 5.r),
            ),
            color: isMine ? cs.shadow : AppColors.primary400,
          ),
          child: Text(
            messageText,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              height: 1.5.h,
              fontWeight: FontWeight.w500,
              color: isMine ? cs.onSurface : AppColors.text700Dark,
            ),
          ),
        ),
        SizedBox(height: 4.h),
        ChatSeenTickAndTime(isMine: isMine, isSeen: seen, isoTime: time),
      ],
    );
  }
}
