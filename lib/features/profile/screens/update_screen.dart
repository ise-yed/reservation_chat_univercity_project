import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart' as ui;
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:reservation_chat_univercity_project/core/themes/app_colors.dart';
import 'package:reservation_chat_univercity_project/core/utils/snakbar.dart';
import 'package:reservation_chat_univercity_project/core/widgets/global_loading_section.dart';
import 'package:reservation_chat_univercity_project/core/widgets/main_button.dart';
import 'package:reservation_chat_univercity_project/core/widgets/reminders_appbar_widget.dart';
import 'package:reservation_chat_univercity_project/features/appointments/service/model/appointment_models.dart';
import 'package:reservation_chat_univercity_project/features/update/models/app_version_info.dart';
import 'package:reservation_chat_univercity_project/features/update/services/update_service.dart';
import 'package:toastification/toastification.dart';

class UpdateScreen extends StatefulWidget {
  const UpdateScreen({
    super.key,
    this.showBack = true,
    this.initialVersionInfo,
  });

  final bool showBack;
  final AppVersionInfo? initialVersionInfo;

  @override
  State<UpdateScreen> createState() => _UpdateScreenState();
}

class _UpdateScreenState extends State<UpdateScreen> {
  final UpdateService _updateService = UpdateService();
  CancelToken? _cancelToken;

  InstalledAppInfo? _installedInfo;
  AppVersionInfo? _availableUpdate;
  bool _isChecking = true;
  bool _isDownloading = false;
  bool _downloadDone = false;
  double _downloadProgress = 0.0;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _availableUpdate =
        widget.initialVersionInfo ?? UpdateService.availableUpdate.value;
    _initAndCheck();
  }

  @override
  void dispose() {
    _cancelToken?.cancel();
    super.dispose();
  }

  Future<void> _initAndCheck({bool showToastOnError = false}) async {
    setState(() {
      _isChecking = true;
      _errorMessage = null;
    });

    final installed = await _updateService.getInstalledAppInfo();
    if (!mounted) return;
    setState(() => _installedInfo = installed);

    try {
      final result = await _updateService.checkForUpdate(throwOnError: true);
      if (!mounted) return;
      setState(() {
        _availableUpdate = result;
        _isChecking = false;
      });
    } catch (e) {
      if (!mounted) return;
      final msg = e.toString().replaceFirst('Exception: ', '');
      setState(() {
        _isChecking = false;
        _errorMessage = msg;
      });
      if (showToastOnError) {
        showCustomSnackBar(
          context: context,
          title: 'error_title'.tr(),
          content: msg,
          status: ToastificationType.error,
        );
      }
    }
  }

  Future<void> _startDownload() async {
    final apkUrl = _availableUpdate?.apkDownloadUrl;
    if (apkUrl == null || apkUrl.trim().isEmpty) {
      showCustomSnackBar(
        context: context,
        title: 'error_title'.tr(),
        content: 'app_update.no_download_link'.tr(),
        status: ToastificationType.error,
      );
      return;
    }

    _cancelToken = CancelToken();
    setState(() {
      _isDownloading = true;
      _downloadDone = false;
      _downloadProgress = 0.0;
      _errorMessage = null;
    });

    try {
      await _updateService.downloadAndInstall(
        apkUrl,
        cancelToken: _cancelToken,
        onProgress: (p) {
          if (mounted) {
            setState(() => _downloadProgress = p);
          }
        },
      );
      if (mounted) {
        setState(() {
          _isDownloading = false;
          _downloadDone = true;
        });
      }
    } catch (e) {
      if (!mounted) return;
      final msg = e.toString().replaceFirst('Exception: ', '');
      setState(() {
        _isDownloading = false;
        _errorMessage = msg;
      });
      showCustomSnackBar(
        context: context,
        title: 'error_title'.tr(),
        content: msg,
        status: ToastificationType.error,
      );
    }
  }

  Future<void> _openInBrowser() async {
    final apkUrl = _availableUpdate?.apkDownloadUrl;
    if (apkUrl == null || apkUrl.trim().isEmpty) return;
    try {
      await _updateService.openInBrowser(apkUrl);
    } catch (e) {
      if (!mounted) return;
      showCustomSnackBar(
        context: context,
        title: 'error_title'.tr(),
        content: e.toString().replaceFirst('Exception: ', ''),
        status: ToastificationType.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isRTL = Directionality.of(context) == ui.TextDirection.rtl;
    final bool isFa = context.locale.languageCode == 'fa';
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final bool hasUpdate = _availableUpdate != null;
    final bool isForce = _availableUpdate?.isForceUpdate == true;
    final bool canGoBack = widget.showBack && !isForce && !_isDownloading;

    final currentVerText = _installedInfo != null
        ? 'v${_installedInfo!.versionName} (Build ${_installedInfo!.buildNumber})'
        : '';

    final rawPercent = (_downloadProgress * 100).toStringAsFixed(0);
    final percentText = isFa ? toPersianDigits(rawPercent) : rawPercent;

    return PopScope(
      canPop: canGoBack,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: SafeArea(
          child: Column(
            children: [
              RemindersAppbarWidget(
                title: 'update_title',
                leadingIcon: canGoBack
                    ? GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => Navigator.pop(context),
                        child: RotatedBox(
                          quarterTurns: isRTL ? 0 : 2,
                          child: SvgPicture.asset(
                            'assets/icons/arrow-right.svg',
                            width: 24.w,
                            height: 24.h,
                            colorFilter: ColorFilter.mode(
                              cs.onSurface,
                              BlendMode.srcIn,
                            ),
                          ),
                        ),
                      )
                    : SizedBox(width: 24.w),
              ),
              if (_isChecking && _availableUpdate == null)
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      GlobalLoadingSection(),
                      SizedBox(height: 12.h),
                      Text(
                        'app_update.checking'.tr(),
                        style: textTheme.bodyMedium?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                )
              else if (hasUpdate)
                Expanded(
                  child: Padding(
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
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'app_update.current_version_label'
                                                .tr(),
                                            style: textTheme.bodySmall
                                                ?.copyWith(
                                                  color: cs.onSurfaceVariant,
                                                ),
                                          ),
                                          Text(
                                            currentVerText,
                                            textDirection: ui.TextDirection.ltr,
                                            style: textTheme.labelMedium
                                                ?.copyWith(color: cs.onSurface),
                                          ),
                                        ],
                                      ),
                                      Padding(
                                        padding: EdgeInsets.symmetric(
                                          vertical: 10.h,
                                        ),
                                        child: Divider(
                                          height: 1,
                                          color: cs.outline,
                                        ),
                                      ),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'app_update.new_version_label'.tr(),
                                            style: textTheme.bodySmall
                                                ?.copyWith(
                                                  color: cs.onSurfaceVariant,
                                                ),
                                          ),
                                          Text(
                                            'v${_availableUpdate!.versionName} (Build ${_availableUpdate!.versionCode})',
                                            textDirection: ui.TextDirection.ltr,
                                            style: textTheme.titleMedium
                                                ?.copyWith(
                                                  color: cs.primary,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                if (_availableUpdate!.releaseNotes
                                    .trim()
                                    .isNotEmpty) ...[
                                  SizedBox(height: 16.h),
                                  Container(
                                    width: double.infinity,
                                    padding: EdgeInsets.all(14.r),
                                    decoration: BoxDecoration(
                                      color: cs.surfaceContainerLow,
                                      borderRadius: BorderRadius.circular(14.r),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'app_update.release_notes_title'.tr(),
                                          style: textTheme.titleMedium
                                              ?.copyWith(
                                                fontSize: 13.5.sp,
                                                fontWeight: FontWeight.w700,
                                                color: cs.onSurface,
                                              ),
                                        ),
                                        SizedBox(height: 8.h),
                                        Text(
                                          _availableUpdate!.releaseNotes.trim(),
                                          style: textTheme.bodySmall?.copyWith(
                                            color: cs.onSurfaceVariant,
                                            height: 1.7,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                                if (_isDownloading) ...[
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
                                      value: _downloadProgress > 0
                                          ? _downloadProgress
                                          : null,
                                      backgroundColor: cs.surfaceContainer,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        cs.primary,
                                      ),
                                      minHeight: 8.h,
                                    ),
                                  ),
                                ],
                                if (_downloadDone) ...[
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
                                            style: textTheme.bodySmall
                                                ?.copyWith(
                                                  color: AppColors
                                                      .statusConfirmedFg,
                                                ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                                if (isForce) ...[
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
                        if (_isDownloading)
                          Padding(
                            padding: EdgeInsets.only(bottom: 24.h),
                            child: CustomElevatedButton(
                              borderColor: cs.error,
                              buttonColor: Theme.of(context)
                                  .scaffoldBackgroundColor,
                              textStyle: textTheme.headlineMedium?.copyWith(
                                color: cs.error,
                              ),
                              onTap: () => _cancelToken?.cancel(),
                              text: 'app_update.cancel_download'.tr(),
                            ),
                          )
                        else ...[
                          CustomElevatedButton(
                            onTap: _startDownload,
                            text: _errorMessage != null
                                ? 'app_update.retry_download'.tr()
                                : 'app_update.download_and_install'.tr(),
                          ),
                          if (_availableUpdate?.apkDownloadUrl?.isNotEmpty ??
                              false) ...[
                            SizedBox(height: 8.h),
                            TextButton.icon(
                              onPressed: _openInBrowser,
                              icon: Icon(Icons.open_in_new_rounded, size: 17.r),
                              label: Text(
                                'app_update.download_in_browser'.tr(),
                              ),
                            ),
                          ],
                          SizedBox(height: 16.h),
                        ],
                      ],
                    ),
                  ),
                )
              else
                Expanded(
                  child: Padding(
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
                          style: textTheme.titleMedium?.copyWith(
                            color: cs.onSurface,
                          ),
                        ),
                        if (_errorMessage != null) ...[
                          SizedBox(height: 14.h),
                          Text(
                            _errorMessage!,
                            textAlign: TextAlign.center,
                            style: textTheme.bodySmall?.copyWith(
                              color: cs.error,
                            ),
                          ),
                        ],
                        const Spacer(),
                        CustomElevatedButton(
                          loading: _isChecking,
                          onTap: () => _initAndCheck(showToastOnError: true),
                          text: 'app_update.check_again'.tr(),
                        ),
                        SizedBox(height: 12.h),
                        if (widget.showBack)
                          Padding(
                            padding: EdgeInsets.only(bottom: 24.h),
                            child: CustomElevatedButton(
                              borderColor: cs.primary,
                              buttonColor: Theme.of(context)
                                  .scaffoldBackgroundColor,
                              textStyle: textTheme.headlineMedium?.copyWith(
                                color: cs.primary,
                              ),
                              onTap: () => Navigator.pop(context),
                              text: 'back'.tr(),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
