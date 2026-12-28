import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:reservation_chat_univercity_project/core/constants/app_setting.dart';
import 'package:reservation_chat_univercity_project/core/themes/app_colors.dart';
import 'package:reservation_chat_univercity_project/core/utils/navigator.dart';
import 'package:reservation_chat_univercity_project/core/widgets/reminders_appbar_widget.dart';
import 'package:reservation_chat_univercity_project/features/profile/bloc/profile_bloc.dart';
import 'package:reservation_chat_univercity_project/features/profile/screens/notification_screen.dart';

/// هدر بالای صفحه خانه (خوش‌آمدگویی کاربر + زنگ اعلان با بج خوانده‌نشده)
class HomeTopHeader extends StatelessWidget {
  const HomeTopHeader({super.key});

  String _resolveUserName() {
    final full = currentUserModel.fullName?.trim() ?? '';
    if (full.isNotEmpty) return full;

    final combined =
        '${currentUserModel.firstName ?? ''} ${currentUserModel.lastName ?? ''}'
            .trim();
    if (combined.isNotEmpty) return combined;

    return 'home.dear_user'.tr();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return SafeArea(
      bottom: false,
      child: RemindersAppbarWidget(
        title: 'home.greeting'.tr(namedArgs: {'name': _resolveUserName()}),
        leadingIcon: Container(
          width: 34.r,
          height: 34.r,
          decoration: BoxDecoration(
            color: AppColors.primary50,
            borderRadius: BorderRadius.circular(10.r),
          ),
          alignment: Alignment.center,
          child: Icon(
            Icons.local_hospital_rounded,
            color: AppColors.primary500,
            size: 22.r,
          ),
        ),
        trailingIcon: GestureDetector(
          onTap: () {
            goScreen(context: context, screen: const NotificationScreen());
          },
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
        ),
      ),
    );
  }
}
