import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart' as ui;
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:reservation_chat_univercity_project/core/themes/app_colors.dart';
import 'package:reservation_chat_univercity_project/core/widgets/format_reminder_date.dart';

/// دکمه بازگشت استاندارد صفحات چت با پشتیبانی RTL/LTR
class ChatBackButton extends StatelessWidget {
  final VoidCallback onTap;
  final Color? color;

  const ChatBackButton({super.key, required this.onTap, this.color});

  @override
  Widget build(BuildContext context) {
    final bool isRTL = Directionality.of(context) == ui.TextDirection.rtl;
    final cs = Theme.of(context).colorScheme;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: RotatedBox(
        quarterTurns: isRTL ? 0 : 2,
        child: SvgPicture.asset(
          'assets/icons/arrow-right.svg',
          width: 24.w,
          height: 24.h,
          colorFilter: ColorFilter.mode(color ?? cs.onSurface, BlendMode.srcIn),
        ),
      ),
    );
  }
}

/// آواتار دایره‌ای کاربر در لیست مکالمات و اپ‌بار اتاق چت
class ChatAvatar extends StatelessWidget {
  final String displayName;
  final double radius;

  const ChatAvatar({super.key, required this.displayName, this.radius = 24});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return CircleAvatar(
      radius: radius.r,
      backgroundColor: cs.primaryContainer,
      child: Text(
        displayName.isNotEmpty
            ? displayName.characters.first
            : 'messaging.unknown_initial'.tr(),
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          color: cs.onPrimaryContainer,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

/// فوتر مشترک ساعت ارسال و تیک خوانده‌شدن زیر حباب همه انواع پیام‌ها
class ChatSeenTickAndTime extends StatelessWidget {
  final bool isMine;
  final bool isSeen;
  final String isoTime;

  const ChatSeenTickAndTime({
    super.key,
    required this.isMine,
    required this.isSeen,
    required this.isoTime,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: isMine
          ? MainAxisAlignment.end
          : MainAxisAlignment.start,
      children: [
        if (isMine) ...[
          SvgPicture.asset(
            isSeen ? 'assets/icons/seen.svg' : 'assets/icons/seen_one.svg',
            width: 20.w,
            height: 20.h,
            colorFilter: ColorFilter.mode(
              isSeen ? AppColors.primary400 : AppColors.text500Light,
              BlendMode.srcIn,
            ),
          ),
          SizedBox(width: 4.w),
        ],
        Text(
          formatReminderDateTime(isoTime)['time'] ?? '',
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(fontSize: 11.25.sp),
        ),
      ],
    );
  }
}
