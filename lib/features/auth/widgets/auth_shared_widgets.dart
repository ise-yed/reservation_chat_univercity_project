import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart' as ui;
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:reservation_chat_univercity_project/core/constants/app_setting.dart';

/// تبدیل خطاهای فیلدی برگشتی از سرور به مپ خوانا برای نمایش زیر فیلدها
Map<String, String> parseAuthFieldErrors(
  Map<String, dynamic>? rawErrors, {
  bool joinMultiple = false,
}) {
  if (rawErrors == null || rawErrors.isEmpty) return const {};

  final parsed = <String, String>{};
  rawErrors.forEach((key, value) {
    if (value is List && value.isNotEmpty) {
      parsed[key] = joinMultiple
          ? value
                .map((e) => e.toString().trim())
                .where((s) => s.isNotEmpty)
                .join('\n')
          : value.first.toString().trim();
    } else if (value != null) {
      parsed[key] = value.toString().trim();
    }
  });
  return parsed;
}

/// لوگوی بالای صفحات ورود و ثبت‌نام (هماهنگ با تم روشن و تیره)
class AuthBrandLogo extends StatelessWidget {
  const AuthBrandLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SvgPicture.asset(
        !isThemeLight.value
            ? 'assets/logo/logo_dark.svg'
            : 'assets/logo/logo_light.svg',
        height: 103.h,
        width: 98.71.w,
      ),
    );
  }
}

/// آیکون SVG استاندارد برای انتهای فیلدهای فرم احراز هویت
class AuthFieldSvgIcon extends StatelessWidget {
  final String assetPath;
  final double? width;
  final double? height;

  const AuthFieldSvgIcon(this.assetPath, {super.key, this.width, this.height});

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      assetPath,
      width: (width ?? 24).w,
      height: (height ?? 24).h,
      colorFilter: ColorFilter.mode(
        Theme.of(context).colorScheme.tertiary,
        BlendMode.srcIn,
      ),
    );
  }
}

/// ردیف متن + دکمه متنی فشرده (ثبت‌نام، ورود، فراموشی رمز)
class AuthInlineLinkRow extends StatelessWidget {
  final String promptText;
  final String actionText;
  final VoidCallback onTap;
  final Color? promptColor;

  const AuthInlineLinkRow({
    super.key,
    required this.promptText,
    required this.actionText,
    required this.onTap,
    this.promptColor,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        Text(
          promptText,
          style: promptColor != null
              ? textTheme.bodySmall?.copyWith(color: promptColor)
              : textTheme.bodySmall,
        ),
        SizedBox(width: 6.w),
        TextButton(
          style: ButtonStyle(
            minimumSize: WidgetStateProperty.all(Size.zero),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            visualDensity: VisualDensity.compact,
            padding: const WidgetStatePropertyAll(EdgeInsets.zero),
          ),
          onPressed: onTap,
          child: Text(actionText, style: textTheme.labelMedium),
        ),
      ],
    );
  }
}

/// متن پذیرش قوانین پایین صفحات ورود و ثبت‌نام
class AuthRulesNotice extends StatelessWidget {
  final VoidCallback? onRulesTap;

  const AuthRulesNotice({super.key, this.onRulesTap});

  @override
  Widget build(BuildContext context) {
    final bool isRTL = Directionality.of(context) == ui.TextDirection.rtl;
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final Color mutedColor = !isThemeLight.value
        ? cs.onTertiary
        : cs.onSecondary;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          '${'sign_up_rules'.tr()} ',
          style: textTheme.bodySmall?.copyWith(color: mutedColor),
        ),
        TextButton(
          style: ButtonStyle(
            minimumSize: WidgetStateProperty.all(Size.zero),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            visualDensity: VisualDensity.compact,
            padding: const WidgetStatePropertyAll(EdgeInsets.zero),
          ),
          onPressed: onRulesTap ?? () {},
          child: Text('premium_rules'.tr(), style: textTheme.labelMedium),
        ),
        if (isRTL)
          Text(
            '${'is'.tr()}.',
            style: textTheme.bodySmall?.copyWith(color: mutedColor),
          ),
      ],
    );
  }
}
