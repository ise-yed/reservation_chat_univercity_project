import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// شمارش معکوس و دکمه ارسال مجدد کد OTP با مدیریت خودکار Timer
class AuthOtpCountdownRow extends StatefulWidget {
  final int initialSeconds;
  final VoidCallback onResend;

  const AuthOtpCountdownRow({
    super.key,
    this.initialSeconds = 120,
    required this.onResend,
  });

  @override
  State<AuthOtpCountdownRow> createState() => _AuthOtpCountdownRowState();
}

class _AuthOtpCountdownRowState extends State<AuthOtpCountdownRow> {
  late final ValueNotifier<int> _secsLeft;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _secsLeft = ValueNotifier<int>(widget.initialSeconds);
    _startCountdown();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _secsLeft.dispose();
    super.dispose();
  }

  void _startCountdown() {
    _timer?.cancel();
    _secsLeft.value = widget.initialSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_secsLeft.value <= 1) {
        _secsLeft.value = 0;
        timer.cancel();
      } else {
        _secsLeft.value -= 1;
      }
    });
  }

  String _format(int totalSeconds) {
    final m = totalSeconds ~/ 60;
    final s = totalSeconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  void _handleResendTap() {
    if (_secsLeft.value > 0) return;
    widget.onResend();
    _startCountdown();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          ValueListenableBuilder<int>(
            valueListenable: _secsLeft,
            builder: (context, secs, _) {
              if (secs > 0) {
                return Text(
                  'ارسال مجدد کد تا ${_format(secs)} دیگر',
                  style: textTheme.bodySmall?.copyWith(
                    color: cs.onSurfaceVariant.withValues(alpha: 0.8),
                    fontSize: 12.sp,
                  ),
                );
              }
              return TextButton(
                onPressed: _handleResendTap,
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  'resend_code'.tr(),
                  style: TextStyle(
                    fontSize: 12.5.sp,
                    fontWeight: FontWeight.w700,
                    color: cs.primary,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
