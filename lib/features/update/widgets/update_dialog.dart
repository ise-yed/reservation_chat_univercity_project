import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/material.dart' as ui;
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:reservation_chat_univercity_project/core/themes/app_colors.dart';
import 'package:reservation_chat_univercity_project/features/appointments/service/model/appointment_models.dart';
import 'package:reservation_chat_univercity_project/features/update/models/app_version_info.dart';
import 'package:reservation_chat_univercity_project/features/update/services/update_service.dart';

class UpdateDialog extends StatefulWidget {
  final AppVersionInfo versionInfo;

  const UpdateDialog({super.key, required this.versionInfo});

  @override
  State<UpdateDialog> createState() => _UpdateDialogState();
}

class _UpdateDialogState extends State<UpdateDialog> {
  final UpdateService _updateService = UpdateService();
  CancelToken? _cancelToken;

  _DownloadState _state = _DownloadState.idle;
  double _progress = 0.0;
  String? _errorMessage;

  @override
  void dispose() {
    _cancelToken?.cancel();
    super.dispose();
  }

  Future<void> _startDownload() async {
    final apkUrl = widget.versionInfo.apkDownloadUrl;
    if (apkUrl == null || apkUrl.trim().isEmpty) {
      setState(() {
        _state = _DownloadState.error;
        _errorMessage = 'app_update.no_download_link'.tr();
      });
      return;
    }

    _cancelToken = CancelToken();
    setState(() {
      _state = _DownloadState.downloading;
      _progress = 0.0;
      _errorMessage = null;
    });

    try {
      await _updateService.downloadAndInstall(
        apkUrl,
        cancelToken: _cancelToken,
        onProgress: (progress) {
          if (mounted) {
            setState(() => _progress = progress);
          }
        },
      );
      if (mounted) {
        setState(() => _state = _DownloadState.done);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _state = _DownloadState.error;
          _errorMessage = e.toString().replaceFirst('Exception: ', '');
        });
      }
    }
  }

  void _cancelDownload() {
    _cancelToken?.cancel();
  }

  Future<void> _openInBrowser() async {
    final apkUrl = widget.versionInfo.apkDownloadUrl;
    if (apkUrl == null || apkUrl.trim().isEmpty) return;
    try {
      await _updateService.openInBrowser(apkUrl);
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString().replaceFirst('Exception: ', '');
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final bool isFa = context.locale.languageCode == 'fa';
    final bool isForce = widget.versionInfo.isForceUpdate;
    final bool isDownloading = _state == _DownloadState.downloading;

    final rawPercent = (_progress * 100).toStringAsFixed(0);
    final percentText = isFa ? toPersianDigits(rawPercent) : rawPercent;

    return PopScope(
      canPop: !isForce && !isDownloading,
      child: AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18.r),
        ),
        backgroundColor: cs.surfaceContainerLowest,
        contentPadding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, 20.h),
        titlePadding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 0),
        title: Row(
          children: [
            Container(
              width: 40.r,
              height: 40.r,
              decoration: BoxDecoration(
                color: cs.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12.r),
              ),
              alignment: Alignment.center,
              child: Icon(
                Icons.system_update_rounded,
                color: cs.primary,
                size: 22.r,
              ),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: Text(
                'app_update.dialog_title'.tr(),
                style: textTheme.headlineMedium?.copyWith(
                  fontSize: 15.5.sp,
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
                ),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
                decoration: BoxDecoration(
                  color: cs.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'app_update.new_version_label'.tr(),
                      style: textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      'v${widget.versionInfo.versionName}',
                      textDirection: ui.TextDirection.ltr,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: cs.primary,
                      ),
                    ),
                  ],
                ),
              ),
              if (widget.versionInfo.releaseNotes.trim().isNotEmpty) ...[
                SizedBox(height: 14.h),
                Text(
                  'app_update.release_notes_title'.tr(),
                  style: textTheme.titleMedium?.copyWith(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w700,
                    color: cs.onSurface,
                  ),
                ),
                SizedBox(height: 6.h),
                Container(
                  constraints: BoxConstraints(maxHeight: 140.h),
                  padding: EdgeInsets.all(10.r),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: SingleChildScrollView(
                    child: Text(
                      widget.versionInfo.releaseNotes.trim(),
                      style: textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                        height: 1.65,
                      ),
                    ),
                  ),
                ),
              ],
              if (isDownloading) ...[
                SizedBox(height: 16.h),
                Text(
                  'app_update.downloading'.tr(
                    namedArgs: {'percent': percentText},
                  ),
                  style: textTheme.labelMedium?.copyWith(color: cs.primary),
                ),
                SizedBox(height: 8.h),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6.r),
                  child: LinearProgressIndicator(
                    value: _progress > 0 ? _progress : null,
                    backgroundColor: cs.surfaceContainer,
                    valueColor: AlwaysStoppedAnimation<Color>(cs.primary),
                    minHeight: 8.h,
                  ),
                ),
              ],
              if (_errorMessage != null) ...[
                SizedBox(height: 12.h),
                Container(
                  padding: EdgeInsets.all(10.r),
                  decoration: BoxDecoration(
                    color: AppColors.statusCancelledBg,
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Text(
                    _errorMessage!,
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.statusCancelledFg,
                    ),
                  ),
                ),
              ],
              if (_state == _DownloadState.done) ...[
                SizedBox(height: 12.h),
                Container(
                  padding: EdgeInsets.all(10.r),
                  decoration: BoxDecoration(
                    color: AppColors.statusConfirmedBg,
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.check_circle_rounded,
                        color: AppColors.statusConfirmedFg,
                        size: 18.r,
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
              SizedBox(height: 18.h),
              Row(
                children: [
                  if (isDownloading)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _cancelDownload,
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: 12.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                        ),
                        child: Text('app_update.cancel_download'.tr()),
                      ),
                    )
                  else ...[
                    if (!isForce) ...[
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(context).pop(),
                          style: OutlinedButton.styleFrom(
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                            side: BorderSide(color: cs.outline),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                          ),
                          child: Text(
                            'app_update.later'.tr(),
                            style: textTheme.labelMedium?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 10.w),
                    ],
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _state == _DownloadState.done && !isForce
                            ? () => Navigator.of(context).pop()
                            : _startDownload,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: cs.primary,
                          foregroundColor: cs.onPrimary,
                          elevation: 0,
                          padding: EdgeInsets.symmetric(vertical: 12.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                        ),
                        child: Text(
                          _state == _DownloadState.done && !isForce
                              ? 'close'.tr()
                              : _state == _DownloadState.error
                              ? 'app_update.retry_download'.tr()
                              : 'app_update.download_and_install'.tr(),
                          style: textTheme.labelMedium?.copyWith(
                            color: cs.onPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              if (_state == _DownloadState.error &&
                  (widget.versionInfo.apkDownloadUrl?.isNotEmpty ?? false)) ...[
                SizedBox(height: 8.h),
                TextButton.icon(
                  onPressed: _openInBrowser,
                  icon: Icon(Icons.open_in_new_rounded, size: 16.r),
                  label: Text('app_update.download_in_browser'.tr()),
                ),
              ],
              if (isForce) ...[
                SizedBox(height: 10.h),
                Text(
                  'app_update.force_notice'.tr(),
                  textAlign: TextAlign.center,
                  style: textTheme.titleSmall?.copyWith(
                    color: AppColors.statusPendingPaymentFg,
                    height: 1.5,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

enum _DownloadState { idle, downloading, done, error }
