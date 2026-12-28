import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:reservation_chat_univercity_project/core/utils/snakbar.dart';
import 'package:reservation_chat_univercity_project/core/widgets/reminders_appbar_widget.dart';
import 'package:reservation_chat_univercity_project/features/profile/widgets/profile_shared_widgets.dart';
import 'package:reservation_chat_univercity_project/features/profile/widgets/update_status_views.dart';
import 'package:reservation_chat_univercity_project/features/update/models/app_version_info.dart';
import 'package:reservation_chat_univercity_project/features/update/services/update_service.dart';
import 'package:toastification/toastification.dart';

class UpdateScreen extends StatefulWidget {
  final bool showBack;
  final AppVersionInfo? initialVersionInfo;

  const UpdateScreen({
    super.key,
    this.showBack = true,
    this.initialVersionInfo,
  });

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
    final bool hasUpdate = _availableUpdate != null;
    final bool isForce = _availableUpdate?.isForceUpdate == true;
    final bool canGoBack = widget.showBack && !isForce && !_isDownloading;

    final currentVerText = _installedInfo != null
        ? 'v${_installedInfo!.versionName} (Build ${_installedInfo!.buildNumber})'
        : '';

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
                    ? const ProfileAppBarBackButton()
                    : SizedBox(width: 24.w),
              ),
              Expanded(
                child: _isChecking && !hasUpdate
                    ? const UpdateCheckingView()
                    : hasUpdate
                    ? UpdateAvailableView(
                        availableUpdate: _availableUpdate!,
                        currentVerText: currentVerText,
                        isDownloading: _isDownloading,
                        downloadDone: _downloadDone,
                        downloadProgress: _downloadProgress,
                        errorMessage: _errorMessage,
                        onStartDownload: _startDownload,
                        onCancelDownload: () => _cancelToken?.cancel(),
                        onOpenInBrowser: _openInBrowser,
                      )
                    : UpdateUpToDateView(
                        currentVerText: currentVerText,
                        errorMessage: _errorMessage,
                        isChecking: _isChecking,
                        showBack: widget.showBack,
                        onCheckAgain: () =>
                            _initAndCheck(showToastOnError: true),
                        onBack: () => Navigator.pop(context),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
