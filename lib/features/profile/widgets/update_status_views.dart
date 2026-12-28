import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart' as ui;
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:reservation_chat_univercity_project/core/themes/app_colors.dart';
import 'package:reservation_chat_univercity_project/core/widgets/global_loading_section.dart';
import 'package:reservation_chat_univercity_project/core/widgets/main_button.dart';
import 'package:reservation_chat_univercity_project/features/appointments/service/model/appointment_models.dart';
import 'package:reservation_chat_univercity_project/features/update/models/app_version_info.dart';

/// حالت در حال بررسی وجود نسخه جدید
class UpdateCheckingView extends StatelessWidget {
  const UpdateCheckingView({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        GlobalLoadingSection(),
        SizedBox(height: 12.h),
        Text(
          'app_update.checking'.tr(),
          style: textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
        ),
      ],
    );
  }
}

/// حالت موجود بودن نسخه جدید به همراه نوار دانلود و توضیحات نسخه
class UpdateAvailableView extends StatelessWidget {
  final AppVersionInfo availableUpdate;
  final String currentVerText;
  final bool isDownloading;
  final bool downloadDone;
  final double downloadProgress;
  final String? errorMessage;
  final VoidCallback onStartDownload;
  final VoidCallback onCancelDownload;
  final VoidCallback onOpenInBrowser;

  const UpdateAvailableView({
    super.key,
    required this.availableUpdate,
    required this.currentVerText,
    required this.isDownloading,
    required this.downloadDone,
    required this.downloadProgress,
    required this.errorMessage,
    required this.onStartDownload,
    required this.onCancelDownload,
    required this.onOpenInBrowser,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final bool isFa = context.locale.languageCode == 'fa';
    final rawPercent = (downloadProgress * 100).toStringAsFixed(0);
    final percentText = isFa ? toPersianDigits(rawPercent) : rawPercent;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  SizedBox(height: 36.h),
                  SvgPicture.asset(
                    'assets/icons/reload.svg',
                    height: 76.h,
                    width: 76.w,
                    colorFilter: const ColorFilter.mode(
                      AppColors.yellowText,
                      BlendMode.srcIn,
                    ),
                  ),
                  SizedBox(height: 20.h),
                  Text(
                    'new_version_available'.tr(),
                    textAlign: TextAlign.center,
                    style: textTheme.headlineMedium?.copyWith(
                      fontSize: 17.sp,
                      fontWeight: FontWeight.w700,
                      color: cs.onSurface,
                    ),
                  ),
                  SizedBox(height: 16.h),
                  Container(
                    padding: EdgeInsets.all(14.r),
                    decoration: BoxDecoration(
                      color: cs.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(14.r),
                      border: Border.all(color: cs.outline),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'app_update.current_version_label'.tr(),
                              style: textTheme.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            Text(
                              currentVerText,
                              textDirection: ui.TextDirection.ltr,
                              style: textTheme.labelMedium?.copyWith(
                                color: cs.onSurface,
                              ),
                            ),
                          ],
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(vertical: 10.h),
                          child: Divider(height: 1, color: cs.outline),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'app_update.new_version_label'.tr(),
                              style: textTheme.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            Text(
                              'v${availableUpdate.versionName} (Build ${availableUpdate.versionCode})',
                              textDirection: ui.TextDirection.ltr,
                              style: textTheme.titleMedium?.copyWith(
                                color: cs.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (availableUpdate.releaseNotes.trim().isNotEmpty) ...[
                    SizedBox(height: 16.h),
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(14.r),
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'app_update.release_notes_title'.tr(),
                            style: textTheme.titleMedium?.copyWith(
                              fontSize: 13.5.sp,
                              fontWeight: FontWeight.w700,
                              color: cs.onSurface,
                            ),
                          ),
                          SizedBox(height: 8.h),
                          Text(
                            availableUpdate.releaseNotes.trim(),
                            style: textTheme.bodySmall?.copyWith(
                              color: cs.onSurfaceVariant,
                              height: 1.7,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (isDownloading) ...[
                    SizedBox(height: 20.h),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        'app_update.downloading'.tr(
                          namedArgs: {'percent': percentText},
                        ),
                        style: textTheme.labelMedium?.copyWith(
                          color: cs.primary,
                        ),
                      ),
                    ),
                    SizedBox(height: 8.h),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6.r),
                      child: LinearProgressIndicator(
                        value: downloadProgress > 0 ? downloadProgress : null,
                        backgroundColor: cs.surfaceContainer,
                        valueColor: AlwaysStoppedAnimation<Color>(cs.primary),
                        minHeight: 8.h,
                      ),
                    ),
                  ],
                  if (downloadDone) ...[
                    SizedBox(height: 16.h),
                    Container(
                      padding: EdgeInsets.all(12.r),
                      decoration: BoxDecoration(
                        color: AppColors.statusConfirmedBg,
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.check_circle_rounded,
                            color: AppColors.statusConfirmedFg,
                            size: 20.r,
                          ),
                          SizedBox(width: 8.w),
                          Expanded(
                            child: Text(
                              'app_update.download_complete'.tr(),
                              style: textTheme.bodySmall?.copyWith(
                                color: AppColors.statusConfirmedFg,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (availableUpdate.isForceUpdate) ...[
                    SizedBox(height: 16.h),
                    Container(
                      padding: EdgeInsets.all(12.r),
                      decoration: BoxDecoration(
                        color: AppColors.statusPendingPaymentBg,
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Text(
                        'app_update.force_notice'.tr(),
                        textAlign: TextAlign.center,
                        style: textTheme.bodySmall?.copyWith(
                          color: AppColors.statusPendingPaymentFg,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                  SizedBox(height: 20.h),
                ],
              ),
            ),
          ),
          if (isDownloading)
            Padding(
              padding: EdgeInsets.only(bottom: 24.h),
              child: CustomElevatedButton(
                borderColor: cs.error,
                buttonColor: Theme.of(context).scaffoldBackgroundColor,
                textStyle: textTheme.headlineMedium?.copyWith(color: cs.error),
                onTap: onCancelDownload,
                text: 'app_update.cancel_download'.tr(),
              ),
            )
          else ...[
            CustomElevatedButton(
              onTap: onStartDownload,
              text: errorMessage != null
                  ? 'app_update.retry_download'.tr()
                  : 'app_update.download_and_install'.tr(),
            ),
            if (availableUpdate.apkDownloadUrl?.isNotEmpty ?? false) ...[
              SizedBox(height: 8.h),
              TextButton.icon(
                onPressed: onOpenInBrowser,
                icon: Icon(Icons.open_in_new_rounded, size: 17.r),
                label: Text('app_update.download_in_browser'.tr()),
              ),
            ],
            SizedBox(height: 16.h),
          ],
        ],
      ),
    );
  }
}

/// حالت به‌روز بودن برنامه
class UpdateUpToDateView extends StatelessWidget {
  final String currentVerText;
  final String? errorMessage;
  final bool isChecking;
  final bool showBack;
  final VoidCallback onCheckAgain;
  final VoidCallback onBack;

  const UpdateUpToDateView({
    super.key,
    required this.currentVerText,
    required this.errorMessage,
    required this.isChecking,
    required this.showBack,
    required this.onCheckAgain,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(height: 84.h),
          SvgPicture.asset(
            'assets/icons/check-circle.svg',
            height: 82.h,
            width: 82.w,
            colorFilter: const ColorFilter.mode(
              AppColors.greenUpdate,
              BlendMode.srcIn,
            ),
          ),
          SizedBox(height: 24.h),
          if (currentVerText.isNotEmpty)
            Text(
              '${'current_version'.tr()} $currentVerText',
              style: textTheme.titleSmall?.copyWith(
                fontSize: 12.75.sp,
                color: cs.onSurfaceVariant,
              ),
            ),
          SizedBox(height: 12.h),
          Text(
            'your_app_is_uptodate'.tr(),
            textAlign: TextAlign.center,
            style: textTheme.titleMedium?.copyWith(color: cs.onSurface),
          ),
          if (errorMessage != null) ...[
            SizedBox(height: 14.h),
            Text(
              errorMessage!,
              textAlign: TextAlign.center,
              style: textTheme.bodySmall?.copyWith(color: cs.error),
            ),
          ],
          const Spacer(),
          CustomElevatedButton(
            loading: isChecking,
            onTap: onCheckAgain,
            text: 'app_update.check_again'.tr(),
          ),
          SizedBox(height: 12.h),
          if (showBack)
            Padding(
              padding: EdgeInsets.only(bottom: 24.h),
              child: CustomElevatedButton(
                borderColor: cs.primary,
                buttonColor: Theme.of(context).scaffoldBackgroundColor,
                textStyle: textTheme.headlineMedium?.copyWith(
                  color: cs.primary,
                ),
                onTap: onBack,
                text: 'back'.tr(),
              ),
            ),
        ],
      ),
    );
  }
}
