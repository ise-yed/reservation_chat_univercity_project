import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:reservation_chat_univercity_project/core/constants/app_setting.dart';
import 'package:reservation_chat_univercity_project/core/notifications/messaging_service.dart';
import 'package:reservation_chat_univercity_project/core/utils/navigator.dart';
import 'package:reservation_chat_univercity_project/core/widgets/main_button.dart';
import 'package:reservation_chat_univercity_project/core/widgets/reminders_appbar_widget.dart';
import 'package:reservation_chat_univercity_project/features/auth/service/auth_service.dart';
import 'package:reservation_chat_univercity_project/features/auth/service/models/user_model.dart';
import 'package:reservation_chat_univercity_project/features/messaging/bloc/chat_bloc.dart';
import 'package:reservation_chat_univercity_project/features/splash/screens/splash_screen.dart';

/// باتم‌شیت تأیید خروج از حساب کاربری
class LogoutDialog extends StatefulWidget {
  const LogoutDialog({super.key});

  @override
  State<LogoutDialog> createState() => _LogoutDialogState();
}

class _LogoutDialogState extends State<LogoutDialog> {
  bool _isLoggingOut = false;

  Future<void> _performLogout() async {
    if (_isLoggingOut) return;
    setState(() => _isLoggingOut = true);

    final oldUserId = currentUserModel.id;
    if (oldUserId != null && oldUserId.isNotEmpty) {
      MessagingService.instance.onLogout(oldUserId);
    }
    context.read<ChatBloc>().add(const ResetChatStateEvent());

    try {
      await AuthServices().logout();
    } catch (_) {}

    await prefs.clear();
    isLogin.value = false;
    currentUserModel = UserModel();

    if (!mounted) return;
    goScreen(
      context: context,
      screen: const SplashScreen(),
      closeAllScreen: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(35)),
      ),
      padding: EdgeInsets.only(bottom: 23.h, right: 24.w, left: 24.w),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RemindersAppbarWidget(
              horizontalPadding: 0,
              title: 'logout'.tr(),
              trailingIcon: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: SvgPicture.asset(
                  'assets/icons/remove.svg',
                  width: 24.w,
                  height: 24.h,
                  colorFilter: ColorFilter.mode(cs.onSurface, BlendMode.srcIn),
                ),
              ),
            ),
            SizedBox(height: 26.h),
            Text(
              'log_out_des'.tr(),
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(color: cs.onSurface),
            ),
            SizedBox(height: 44.h),
            Row(
              children: [
                Expanded(
                  child: CustomElevatedButton(
                    textStyle: textTheme.headlineMedium?.copyWith(
                      fontSize: 12.75.sp,
                    ),
                    onTap: _isLoggingOut ? null : () => Navigator.pop(context),
                    text: 'cancel'.tr(),
                    buttonColor: cs.surfaceTint,
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: CustomElevatedButton(
                    loading: _isLoggingOut,
                    textStyle: textTheme.headlineMedium?.copyWith(
                      fontSize: 12.75.sp,
                      color: cs.onInverseSurface,
                    ),
                    buttonColor: cs.tertiaryFixedDim,
                    onTap: _performLogout,
                    text: 'logout'.tr(),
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
