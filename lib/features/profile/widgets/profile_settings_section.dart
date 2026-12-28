import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart' as ui;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:reservation_chat_univercity_project/core/constants/app_constants.dart';
import 'package:reservation_chat_univercity_project/core/constants/app_setting.dart';
import 'package:reservation_chat_univercity_project/core/localization/locale_initializer.dart';
import 'package:reservation_chat_univercity_project/core/themes/app_colors.dart';
import 'package:reservation_chat_univercity_project/core/widgets/dropdown.dart';
import 'package:reservation_chat_univercity_project/features/profile/widgets/profile_home_item_widget.dart';
import 'package:reservation_chat_univercity_project/features/profile/widgets/profile_shared_widgets.dart';
import 'package:reservation_chat_univercity_project/features/support/bloc/support_bloc.dart';
import 'package:reservation_chat_univercity_project/features/update/models/app_version_info.dart';
import 'package:reservation_chat_univercity_project/features/update/services/update_service.dart';

/// بخش تنظیمات صفحه پروفایل (حالت تاریک، زبان، بروزرسانی، پشتیبانی و خروج)
class ProfileSettingsSection extends StatelessWidget {
  final int unreadTicketCount;
  final ValueChanged<int> onUnreadTicketCountChanged;
  final VoidCallback onUpdateTap;
  final VoidCallback onSupportTap;
  final VoidCallback onLogoutTap;

  const ProfileSettingsSection({
    super.key,
    required this.unreadTicketCount,
    required this.onUnreadTicketCountChanged,
    required this.onUpdateTap,
    required this.onSupportTap,
    required this.onLogoutTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final languageOptions = [
      FilterModel(name: 'language_fa'.tr(), code: AppLanguages.codeFa),
      FilterModel(name: 'language_en'.tr(), code: AppLanguages.codeEn),
    ];
    final defaultLanguageTitle =
        context.locale.languageCode == AppLanguages.fa.languageCode
        ? 'language_fa'.tr()
        : 'language_en'.tr();

    return ProfileSectionCard(
      title: 'settings'.tr(),
      children: [
        ValueListenableBuilder<bool>(
          valueListenable: isThemeLight,
          builder: (context, isLight, _) {
            return ProfileHomeItem(
              iconPath: 'assets/icons/half_moon.svg',
              title: 'dark_mode'.tr(),
              trailing: Container(
                margin: EdgeInsets.only(left: 4.w),
                width: 32.w,
                height: 32.h,
                child: Transform.scale(
                  scale: 0.65,
                  child: Directionality(
                    textDirection: ui.TextDirection.ltr,
                    child: CupertinoSwitch(
                      value: !isLight,
                      onChanged: (_) async {
                        isThemeLight.value = !isThemeLight.value;
                        await prefs.setBool(
                          AppConstants.isThemeLight,
                          isThemeLight.value,
                        );
                      },
                      thumbColor: AppColors.primary400,
                      inactiveThumbColor: Colors.grey.shade500,
                      activeTrackColor: AppColors.primary400.withValues(
                        alpha: 0.4,
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
        Row(
          children: [
            SizedBox(
              height: 24.h,
              width: 24.w,
              child: Icon(
                Icons.language_rounded,
                size: 24.r,
                color: cs.onSecondary,
              ),
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: DropdownWidget(
                invertIconOnOpen: true,
                defaultTitle: defaultLanguageTitle,
                hintTextstyle: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                buttonStyleDataColor: cs.shadow,
                buttonStyleDataPadding: const EdgeInsetsDirectional.only(
                  end: 0,
                ),
                height: 52,
                dataList: languageOptions,
                hintText: 'select_language'.tr(),
                onChanged: (value) async {
                  if (value == null) return;
                  if (value.code == AppLanguages.codeFa &&
                      context.locale.languageCode !=
                          AppLanguages.fa.languageCode) {
                    await context.setLocale(AppLanguages.fa);
                    await persistUserSelectedLocale(AppLanguages.fa);
                  } else if (value.code == AppLanguages.codeEn &&
                      context.locale.languageCode !=
                          AppLanguages.en.languageCode) {
                    await context.setLocale(AppLanguages.en);
                    await persistUserSelectedLocale(AppLanguages.en);
                  }
                },
              ),
            ),
          ],
        ),
        ValueListenableBuilder<AppVersionInfo?>(
          valueListenable: UpdateService.availableUpdate,
          builder: (context, updateInfo, _) {
            return ProfileHomeItem(
              showRedDot: updateInfo != null,
              iconPath: 'assets/icons/reload.svg',
              title: 'update'.tr(),
              onTap: onUpdateTap,
            );
          },
        ),
        BlocConsumer<SupportBloc, SupportState>(
          listener: (context, state) {
            if (state is UnreadCountLoadedState) {
              onUnreadTicketCountChanged(state.unreadCount);
            }
          },
          builder: (context, state) {
            return ProfileHomeItem(
              onTap: onSupportTap,
              showRedDot: unreadTicketCount > 0,
              iconPath: 'assets/icons/headphones.svg',
              title: 'support'.tr(),
            );
          },
        ),
        ProfileHomeItem(
          iconPath: 'assets/icons/logout.svg',
          title: 'logout'.tr(),
          onTap: onLogoutTap,
        ),
      ],
    );
  }
}
