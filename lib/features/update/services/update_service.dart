import 'dart:io'
    if (dart.library.html) 'package:reservation_chat_univercity_project/core/utils/io_stub.dart'
    as io;

import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:open_filex/open_filex.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:reservation_chat_univercity_project/core/constants/app_setting.dart';
import 'package:reservation_chat_univercity_project/core/utils/api_provider.dart';
import 'package:reservation_chat_univercity_project/core/utils/web_app_refresh.dart';
import 'package:reservation_chat_univercity_project/features/update/models/app_version_info.dart';
import 'package:url_launcher/url_launcher.dart';

class UpdateService {
  static const String _versionEndpoint = 'app/version/latest/';

  /// وضعیت سراسری وجود نسخه جدید برای نمایش نقطه قرمز در صفحه پروفایل
  static final ValueNotifier<AppVersionInfo?> availableUpdate =
      ValueNotifier<AppVersionInfo?>(null);

  /// جلوگیری از نمایش تکراری دیالوگ آپدیت اختیاری در یک نشست
  static bool _optionalDialogShownThisSession = false;

  /// نمونه Dio مجزا برای دانلود فایل APK بدون ارسال هدر Authorization
  static final Dio _downloadDio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(minutes: 10),
      followRedirects: true,
    ),
  );

  static bool get optionalDialogShown => _optionalDialogShownThisSession;

  static void markOptionalDialogShown() {
    _optionalDialogShownThisSession = true;
  }

  static void resetSessionDialogFlag() {
    _optionalDialogShownThisSession = false;
  }

  Future<InstalledAppInfo> getInstalledAppInfo() async {
    try {
      final info = await PackageInfo.fromPlatform();
      final build =
          int.tryParse(info.buildNumber) ?? int.tryParse(appBuildVersion) ?? 1;
      final version = info.version.trim().isNotEmpty
          ? info.version.trim()
          : appVersion;
      return InstalledAppInfo(versionName: version, buildNumber: build);
    } catch (_) {
      return InstalledAppInfo(
        versionName: appVersion,
        buildNumber: int.tryParse(appBuildVersion) ?? 1,
      );
    }
  }

  /// بررسی وجود نسخه جدید از سرور
  Future<AppVersionInfo?> checkForUpdate({bool throwOnError = false}) async {
    try {
      final installed = await getInstalledAppInfo();
      final response = await apiProvider.get(
        _versionEndpoint,
        queryParameters: {'current_version_code': installed.buildNumber},
      );

      if (response.statusCode != 200 ||
          response.data is! Map<String, dynamic>) {
        if (throwOnError) {
          throw Exception('app_update.check_failed'.tr());
        }
        return null;
      }

      final rawServer = AppVersionInfo.fromJson(
        response.data as Map<String, dynamic>,
      );

      if (rawServer.versionCode > installed.buildNumber) {
        final effective = rawServer.copyWith(
          isForceUpdate: rawServer.isForceForBuild(installed.buildNumber),
        );
        availableUpdate.value = effective;
        return effective;
      }

      availableUpdate.value = null;
      return null;
    } catch (e) {
      if (throwOnError) {
        rethrow;
      }
      return null;
    }
  }

  /// دانلود و نصب نسخه جدید (سازگار با Android / iOS / Web)
  Future<void> downloadAndInstall(
    String apkUrl, {
    required void Function(double progress) onProgress,
    CancelToken? cancelToken,
  }) async {
    final trimmedUrl = apkUrl.trim();
    if (trimmedUrl.isEmpty) {
      throw Exception('app_update.no_download_link'.tr());
    }

    if (kIsWeb) {
      await refreshWebAppSafely();
      return;
    }

    if (defaultTargetPlatform != TargetPlatform.android) {
      await openInBrowser(trimmedUrl);
      return;
    }

    // Android: request install-unknown-apps permission
    final installStatus = await Permission.requestInstallPackages.status;
    if (!installStatus.isGranted) {
      final result = await Permission.requestInstallPackages.request();
      if (!result.isGranted) {
        throw Exception('app_update.install_permission_denied'.tr());
      }
    }

    final tempDir = await getTemporaryDirectory();
    final savePath = '${tempDir.path}/darmanyar_update.apk';
    final file = io.File(savePath);
    if (await file.exists()) {
      await file.delete();
    }

    try {
      await _downloadDio.download(
        trimmedUrl,
        savePath,
        cancelToken: cancelToken,
        onReceiveProgress: (received, total) {
          if (total > 0) {
            onProgress((received / total).clamp(0.0, 1.0));
          }
        },
      );
    } on DioException catch (e) {
      if (CancelToken.isCancel(e)) {
        throw Exception('app_update.download_cancelled'.tr());
      }
      throw Exception(e.message ?? 'app_update.check_failed'.tr());
    }

    final openResult = await OpenFilex.open(
      savePath,
      type: 'application/vnd.android.package-archive',
    );
    if (openResult.type != ResultType.done) {
      throw Exception('app_update.open_installer_failed'.tr());
    }
  }

  Future<void> openInBrowser(String url) async {
    final uri = Uri.tryParse(url.trim());
    if (uri == null ||
        !await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw Exception('error.link'.tr());
    }
  }
}
