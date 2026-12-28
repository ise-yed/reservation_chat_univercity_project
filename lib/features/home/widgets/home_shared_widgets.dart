import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart' as ui;
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:reservation_chat_univercity_project/core/themes/app_colors.dart';

/// دکمه بازگشت استاندارد برای اپ‌بار صفحات فیچر خانه
class HomeAppBarBackButton extends StatelessWidget {
  final VoidCallback? onTap;

  const HomeAppBarBackButton({super.key, this.onTap});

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

/// تیتر بخش‌های صفحه خانه با خط عمودی رنگی و دکمه اختیاری «مشاهده همه»
class HomeSectionHeader extends StatelessWidget {
  final String title;
  final double fontSize;
  final Widget? trailing;

  const HomeSectionHeader({
    super.key,
    required this.title,
    this.fontSize = 16.5,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              width: 6.w,
              height: 18.h,
              decoration: BoxDecoration(
                color: AppColors.primary500,
                borderRadius: BorderRadius.circular(50.r),
              ),
            ),
            SizedBox(width: 6.w),
            Text(
              title,
              style: textTheme.headlineMedium?.copyWith(
                fontSize: fontSize.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

/// آواتار حرف اول نام پزشک (مشترک در کارت‌های خانه و صفحه تخصص)
class HomeDoctorAvatar extends StatelessWidget {
  final String fullName;
  final double borderRadius;

  const HomeDoctorAvatar({
    super.key,
    required this.fullName,
    this.borderRadius = 16,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final String initial = fullName.trim().isNotEmpty
        ? fullName.trim().substring(0, 1)
        : 'booking.default_doctor_initial'.tr();

    return Container(
      width: 64.r,
      height: 64.r,
      decoration: BoxDecoration(
        color: AppColors.primary50,
        borderRadius: BorderRadius.circular(borderRadius.r),
      ),
      alignment: Alignment.center,
      child: Text(
        initial,
        style: textTheme.headlineMedium?.copyWith(
          fontSize: 22.sp,
          color: AppColors.primary500,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// کارت اطمینان و پشتیبانی پایین صفحه خانه
class HomeSupportAssuranceCard extends StatelessWidget {
  const HomeSupportAssuranceCard({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        children: [
          Container(
            width: 40.r,
            height: 40.r,
            decoration: BoxDecoration(
              color: cs.surfaceContainerLowest,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.security_rounded,
              size: 20.r,
              color: AppColors.primary500,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'home.support_card_title'.tr(),
                  style: textTheme.labelMedium?.copyWith(
                    color: cs.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  'home.support_card_desc'.tr(),
                  style: textTheme.bodySmall?.copyWith(
                    color: cs.onSurfaceVariant,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
