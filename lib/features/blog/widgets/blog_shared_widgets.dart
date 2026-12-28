import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart' as ui;
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:reservation_chat_univercity_project/features/appointments/service/model/appointment_models.dart';
import 'package:shamsi_date/shamsi_date.dart';

/// فرمت تاریخ انتشار مقاله بر اساس زبان فعال (شمسی برای فارسی، میلادی برای انگلیسی)
String formatBlogDate(BuildContext context, String? isoString) {
  if (isoString == null || isoString.isEmpty) return '';
  final dt = DateTime.tryParse(isoString)?.toLocal();
  if (dt == null) return '';

  final bool isFa = context.locale.languageCode == 'fa';
  if (isFa) {
    final j = Jalali.fromDateTime(dt);
    final raw =
        '${j.year}/${j.month.toString().padLeft(2, '0')}/${j.day.toString().padLeft(2, '0')}';
    return toPersianDigits(raw);
  }
  return DateFormat('MMM d, yyyy', 'en').format(dt);
}

/// فرمت متن مدت زمان مطالعه مقاله
String formatBlogReadingTime(BuildContext context, int minutes) {
  final bool isFa = context.locale.languageCode == 'fa';
  final formattedMinutes = isFa
      ? toPersianDigits(minutes.toString())
      : minutes.toString();
  return 'blog.reading_time'.tr(namedArgs: {'minutes': formattedMinutes});
}

/// دکمه بازگشت استاندارد برای اپ‌بار صفحه جزئیات مقاله
class BlogAppBarBackButton extends StatelessWidget {
  final VoidCallback? onTap;

  const BlogAppBarBackButton({super.key, this.onTap});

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

/// برچسب کوچک تگ مقاله (مشترک در کارت و صفحه جزئیات)
class BlogTagChip extends StatelessWidget {
  final String label;
  final bool compact;

  const BlogTagChip({super.key, required this.label, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8.w : 10.w,
        vertical: compact ? 2.h : 4.h,
      ),
      decoration: BoxDecoration(
        color: cs.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(50.r),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: (compact ? textTheme.titleSmall : textTheme.labelMedium)
            ?.copyWith(
              color: cs.primary,
              fontSize: compact ? 10.5.sp : 11.5.sp,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}

/// نمای خالی هنگام نبود مقاله مطابق جستجو یا فیلتر
class BlogEmptyState extends StatelessWidget {
  const BlogEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 28.w, vertical: 48.h),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 68.r,
              height: 68.r,
              decoration: BoxDecoration(
                color: cs.surfaceContainerLow,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(
                Icons.article_outlined,
                size: 32.r,
                color: cs.onSurfaceVariant,
              ),
            ),
            SizedBox(height: 14.h),
            Text(
              'blog.no_blogs_found'.tr(),
              style: textTheme.headlineMedium?.copyWith(
                fontSize: 15.5.sp,
                fontWeight: FontWeight.w700,
                color: cs.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 6.h),
            Text(
              'blog.no_blogs_desc'.tr(),
              style: textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
