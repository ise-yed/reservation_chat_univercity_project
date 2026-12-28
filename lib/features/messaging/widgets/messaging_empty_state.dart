import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// حالت خالی صفحه فهرست مکالمات
class MessagingEmptyStateWidget extends StatelessWidget {
  const MessagingEmptyStateWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(
              'assets/icons/chat_2.svg',
              height: 72.h,
              width: 72.w,
              colorFilter: ColorFilter.mode(cs.onTertiary, BlendMode.srcIn),
            ),
            SizedBox(height: 32.h),
            Text(
              'messaging.empty_conversations_title'.tr(),
              style: textTheme.headlineMedium,
            ),
            SizedBox(height: 12.h),
            Text(
              'messaging.empty_conversations_desc'.tr(),
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(height: 1.6),
            ),
          ],
        ),
      ),
    );
  }
}
