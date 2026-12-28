import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart' as ui;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:reservation_chat_univercity_project/features/profile/bloc/profile_bloc.dart';

/// دکمه بازگشت استاندارد اپ‌بار صفحات پروفایل
class ProfileAppBarBackButton extends StatelessWidget {
  final VoidCallback? onTap;

  const ProfileAppBarBackButton({super.key, this.onTap});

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

/// آیکون زنگ اعلان با بج خوانده‌نشده در هدر صفحه پروفایل
class ProfileNotificationBellButton extends StatelessWidget {
  final VoidCallback onTap;

  const ProfileNotificationBellButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: Stack(
        children: [
          SizedBox(
            height: 28.h,
            child: SvgPicture.asset(
              'assets/icons/notification.svg',
              width: 24.w,
              height: 24.h,
              colorFilter: ColorFilter.mode(cs.onSurface, BlendMode.srcIn),
            ),
          ),
          BlocBuilder<ProfileBloc, ProfileState>(
            buildWhen: (_, current) =>
                current is NotificationDataSuccessState ||
                current is NotificationDataLoadingState ||
                current is NotificationDataFailedState,
            builder: (context, state) {
              if (state is! NotificationDataSuccessState) {
                return const SizedBox.shrink();
              }
              final hasBadge =
                  state.notificationModel != null &&
                  state.notificationModel!.unseen != 0;
              if (!hasBadge) return const SizedBox.shrink();

              return Positioned(
                right: 1.w,
                top: 0,
                child: Container(
                  width: 11.w,
                  height: 11.h,
                  decoration: BoxDecoration(
                    color: cs.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: cs.shadow, width: 1.5),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

/// کارت گروه‌بندی بخش‌های صفحه پروفایل («پروفایل»، «تنظیمات»)
class ProfileSectionCard extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const ProfileSectionCard({
    super.key,
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 24.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(right: 8.w),
            child: Text(
              title,
              style: textTheme.titleMedium?.copyWith(color: cs.onSecondary),
            ),
          ),
          SizedBox(height: 15.h),
          Container(
            padding: EdgeInsets.symmetric(vertical: 20.h, horizontal: 20.w),
            decoration: BoxDecoration(
              color: cs.shadow,
              borderRadius: BorderRadius.circular(25.r),
            ),
            child: Column(spacing: 8.h, children: children),
          ),
        ],
      ),
    );
  }
}

/// نمای خالی صفحه اعلان‌ها
class NotificationEmptyState extends StatelessWidget {
  const NotificationEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80.r,
              height: 80.r,
              decoration: BoxDecoration(
                color: cs.surfaceContainerHighest.withValues(alpha: 0.5),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: SvgPicture.asset(
                  'assets/icons/notification.svg',
                  width: 36.r,
                  height: 36.r,
                  colorFilter: ColorFilter.mode(
                    cs.onSurfaceVariant.withValues(alpha: 0.5),
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ),
            SizedBox(height: 18.h),
            Text(
              'notif_empty'.tr(),
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
