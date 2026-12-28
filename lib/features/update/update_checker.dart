import 'package:flutter/material.dart';
import 'package:reservation_chat_univercity_project/features/update/services/update_service.dart';
import 'package:reservation_chat_univercity_project/features/update/widgets/update_dialog.dart';

/// بررسی نسخه جدید و نمایش دیالوگ در ورود به اپ
Future<void> checkAndShowUpdateDialog(
  BuildContext context, {
  bool forceShow = false,
}) async {
  try {
    final updateService = UpdateService();
    final versionInfo =
        UpdateService.availableUpdate.value ??
        await updateService.checkForUpdate();

    if (versionInfo == null) return;

    if (!versionInfo.isForceUpdate &&
        !forceShow &&
        UpdateService.optionalDialogShown) {
      return;
    }

    if (!context.mounted) return;

    if (!versionInfo.isForceUpdate) {
      UpdateService.markOptionalDialogShown();
    }

    await showDialog<void>(
      context: context,
      barrierDismissible: !versionInfo.isForceUpdate,
      builder: (_) => UpdateDialog(versionInfo: versionInfo),
    );
  } catch (_) {
    // خطاهای شبکه هنگام بررسی خودکار مانع کار کاربر نمی‌شوند
  }
}
