import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:reservation_chat_univercity_project/core/themes/app_colors.dart';

/// کارت خلاصه تراکنش در صفحه درگاه پرداخت
class PaymentTransactionSummaryCard extends StatelessWidget {
  final String? doctorName;
  final String? offeringTitle;
  final String? amountText;

  const PaymentTransactionSummaryCard({
    super.key,
    this.doctorName,
    this.offeringTitle,
    this.amountText,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: EdgeInsets.all(18.r),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.text200Light),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44.r,
                height: 44.r,
                decoration: BoxDecoration(
                  color: AppColors.primary50,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.security_rounded,
                  color: AppColors.primary500,
                  size: 24.r,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'payment.secure_title'.tr(),
                      style: textTheme.headlineMedium?.copyWith(
                        fontSize: 15.5.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      'payment.mock_subtitle'.tr(),
                      style: textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Padding(
            padding: EdgeInsets.symmetric(vertical: 14.h),
            child: const Divider(height: 1, color: AppColors.text200Light),
          ),
          if (doctorName != null) ...[
            _PaymentInfoRow(
              label: 'payment.doctor_label'.tr(),
              value: doctorName!,
            ),
            SizedBox(height: 8.h),
          ],
          if (offeringTitle != null) ...[
            _PaymentInfoRow(
              label: 'payment.service_type_label'.tr(),
              value: offeringTitle!,
            ),
            SizedBox(height: 8.h),
          ],
          if (amountText != null)
            _PaymentInfoRow(
              label: 'booking.payable_amount'.tr(),
              value: '$amountText ${'toman'.tr()}',
              isBold: true,
            ),
        ],
      ),
    );
  }
}

class _PaymentInfoRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isBold;

  const _PaymentInfoRow({
    required this.label,
    required this.value,
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: textTheme.titleMedium?.copyWith(
              fontWeight: isBold ? FontWeight.w700 : FontWeight.w600,
              color: isBold ? AppColors.primary500 : cs.onSurface,
            ),
          ),
        ),
      ],
    );
  }
}

/// کارت نمایش وضعیت موفقیت یا شکست تراکنش
class PaymentResultCard extends StatelessWidget {
  final bool isSuccess;
  final String title;
  final String subtitle;

  const PaymentResultCard({
    super.key,
    required this.isSuccess,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final bgColor = isSuccess
        ? AppColors.statusConfirmedBg
        : AppColors.statusCancelledBg;
    final fgColor = isSuccess
        ? AppColors.statusConfirmedFg
        : AppColors.statusCancelledFg;

    return Container(
      padding: EdgeInsets.all(18.r),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        children: [
          Icon(
            isSuccess ? Icons.verified_rounded : Icons.error_outline_rounded,
            size: 44.r,
            color: fgColor,
          ),
          SizedBox(height: 10.h),
          Text(
            title,
            style: textTheme.headlineMedium?.copyWith(
              fontSize: 16.sp,
              fontWeight: FontWeight.w700,
              color: fgColor,
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: textTheme.bodySmall?.copyWith(
              color: cs.onSurface,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}
