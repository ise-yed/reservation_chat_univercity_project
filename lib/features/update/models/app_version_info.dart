class AppVersionInfo {
  final String versionName;
  final int versionCode;
  final int minSupportedVersionCode;
  final String? apkDownloadUrl;
  final String releaseNotes;
  final bool isForceUpdate;

  const AppVersionInfo({
    required this.versionName,
    required this.versionCode,
    required this.minSupportedVersionCode,
    this.apkDownloadUrl,
    required this.releaseNotes,
    required this.isForceUpdate,
  });

  bool isForceForBuild(int currentBuildNumber) {
    return isForceUpdate || currentBuildNumber < minSupportedVersionCode;
  }

  AppVersionInfo copyWith({bool? isForceUpdate}) {
    return AppVersionInfo(
      versionName: versionName,
      versionCode: versionCode,
      minSupportedVersionCode: minSupportedVersionCode,
      apkDownloadUrl: apkDownloadUrl,
      releaseNotes: releaseNotes,
      isForceUpdate: isForceUpdate ?? this.isForceUpdate,
    );
  }

  factory AppVersionInfo.fromJson(Map<String, dynamic> json) {
    return AppVersionInfo(
      versionName: (json['version_name'] ?? '1.0.0').toString(),
      versionCode: (json['version_code'] as num?)?.toInt() ?? 1,
      minSupportedVersionCode:
          (json['min_supported_version_code'] as num?)?.toInt() ?? 1,
      apkDownloadUrl: json['apk_download_url']?.toString(),
      releaseNotes: (json['release_notes'] ?? '').toString(),
      isForceUpdate: json['is_force_update'] == true,
    );
  }
}

class InstalledAppInfo {
  final String versionName;
  final int buildNumber;

  const InstalledAppInfo({
    required this.versionName,
    required this.buildNumber,
  });
}
