import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:reservation_chat_univercity_project/core/constants/app_setting.dart';
import 'package:reservation_chat_univercity_project/core/utils/navigator.dart';
import 'package:reservation_chat_univercity_project/core/widgets/reminders_appbar_widget.dart';
import 'package:reservation_chat_univercity_project/features/auth/screens/change_password.dart';
import 'package:reservation_chat_univercity_project/features/profile/bloc/profile_bloc.dart';
import 'package:reservation_chat_univercity_project/features/profile/screens/edit_profile_screen.dart';
import 'package:reservation_chat_univercity_project/features/profile/screens/notification_screen.dart';
import 'package:reservation_chat_univercity_project/features/profile/screens/update_screen.dart';
import 'package:reservation_chat_univercity_project/features/profile/widgets/logout_dialog.dart';
import 'package:reservation_chat_univercity_project/features/profile/widgets/profile_header_card.dart';
import 'package:reservation_chat_univercity_project/features/profile/widgets/profile_home_item_widget.dart';
import 'package:reservation_chat_univercity_project/features/profile/widgets/profile_settings_section.dart';
import 'package:reservation_chat_univercity_project/features/profile/widgets/profile_shared_widgets.dart';
import 'package:reservation_chat_univercity_project/features/root/root_screen.dart';
import 'package:reservation_chat_univercity_project/features/support/bloc/support_bloc.dart';
import 'package:reservation_chat_univercity_project/features/support/screens/ticket_list_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int _unreadTicketCount = 0;

  @override
  void initState() {
    super.initState();
    final bloc = context.read<ProfileBloc>();
    bloc.add(const GetCurrentUserEvent());
    bloc.add(const NotificationDataEvent(page: 1, limit: 2, callSeen: false));
    context.read<SupportBloc>().add(LoadUnreadCountEvent());
  }

  Future<void> _openSupport() async {
    await goScreen(context: context, screen: const TicketListScreen());
    if (mounted) {
      context.read<SupportBloc>().add(LoadUnreadCountEvent());
    }
  }

  void _showLogoutSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => const LogoutDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            children: [
              RemindersAppbarWidget(
                title: 'user_account'.tr(),
                leadingIcon: ProfileAppBarBackButton(
                  onTap: () {
                    if (Navigator.canPop(context)) {
                      Navigator.pop(context);
                    } else {
                      currentIndex.value = 0;
                    }
                  },
                ),
                trailingIcon: ProfileNotificationBellButton(
                  onTap: () {
                    goScreen(
                      context: context,
                      screen: const NotificationScreen(),
                    );
                  },
                ),
              ),
              const ProfileHeaderCard(),
              SizedBox(height: 16.h),
              ProfileSectionCard(
                title: 'profile'.tr(),
                children: [
                  ProfileHomeItem(
                    iconPath: 'assets/icons/edit_fill.svg',
                    title: 'user_account_edit'.tr(),
                    onTap: () => goScreen(
                      context: context,
                      screen: EditProfileScreen(
                        initial: currentUserModel,
                        isEdit: true,
                      ),
                    ),
                  ),
                  ProfileHomeItem(
                    iconPath: 'assets/icons/lock.svg',
                    title: 'change_password'.tr(),
                    onTap: () => goScreen(
                      context: context,
                      screen: ChangePasswordScreen(
                        isReset: false,
                        email: currentUserModel.email,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 28.h),
              ProfileSettingsSection(
                unreadTicketCount: _unreadTicketCount,
                onUnreadTicketCountChanged: (count) {
                  setState(() => _unreadTicketCount = count);
                },
                onUpdateTap: () {
                  goScreen(
                    context: context,
                    screen: const UpdateScreen(showBack: true),
                  );
                },
                onSupportTap: _openSupport,
                onLogoutTap: _showLogoutSheet,
              ),
              SizedBox(height: 100.h),
            ],
          ),
        ),
      ),
    );
  }
}
