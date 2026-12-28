import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:reservation_chat_univercity_project/core/constants/app_setting.dart';
import 'package:reservation_chat_univercity_project/features/profile/bloc/profile_bloc.dart';

/// هدر اطلاعات کاربر (آواتار، نام و شماره تماس/ایمیل) در صفحه پروفایل
class ProfileHeaderCard extends StatelessWidget {
  const ProfileHeaderCard({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return BlocBuilder<ProfileBloc, ProfileState>(
      buildWhen: (_, current) =>
          current is EditProfileSuccess || current is GetCurrentUserSuccess,
      builder: (context, state) {
        final user = currentUserModel;

        String displayName = '';
        if (user.fullName != null && user.fullName!.trim().isNotEmpty) {
          displayName = user.fullName!.trim();
        } else if (user.firstName != null &&
            user.firstName!.trim().isNotEmpty) {
          displayName = '${user.firstName} ${user.lastName ?? ''}'.trim();
        } else if (user.email != null && user.email!.trim().isNotEmpty) {
          displayName = user.email!.trim();
        }

        String subInfo = '';
        if (user.phoneNumber != null && user.phoneNumber!.trim().isNotEmpty) {
          subInfo = user.phoneNumber!.trim();
        } else if (user.email != null &&
            user.email!.trim().isNotEmpty &&
            displayName != user.email) {
          subInfo = user.email!.trim();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              height: 82.r,
              width: 82.r,
              child: ClipOval(
                child: Container(
                  width: 82.r,
                  height: 82.r,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: cs.primary.withValues(alpha: 0.12),
                    border: Border.all(
                      color: cs.primary.withValues(alpha: 0.25),
                      width: 2,
                    ),
                  ),
                  child: Center(
                    child: SvgPicture.asset(
                      'assets/icons/user-circle.svg',
                      width: 44.r,
                      height: 44.r,
                      colorFilter: ColorFilter.mode(
                        cs.primary,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (displayName.isNotEmpty) ...[
              SizedBox(height: 10.h),
              Text(displayName, style: textTheme.titleMedium),
            ],
            if (subInfo.isNotEmpty) ...[
              SizedBox(height: 4.h),
              Text(
                subInfo,
                style: textTheme.bodyMedium?.copyWith(color: cs.onSecondary),
              ),
            ],
          ],
        );
      },
    );
  }
}
