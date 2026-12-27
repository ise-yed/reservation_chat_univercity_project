import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:reservation_chat_univercity_project/core/themes/app_colors.dart';
import 'package:reservation_chat_univercity_project/core/utils/app_error.dart';
import 'package:reservation_chat_univercity_project/features/appointments/service/appointment_service.dart';
import 'package:url_launcher/url_launcher.dart';

class PaymentGatewayScreen extends StatefulWidget {
  final String payUrl;
  final String? paymentId;
  final String? doctorName;
  final String? offeringTitle;
  final String? amountText;

  const PaymentGatewayScreen({
    super.key,
    required this.payUrl,
    this.paymentId,
    this.doctorName,
    this.offeringTitle,
    this.amountText,
  });

  @override
  State<PaymentGatewayScreen> createState() => _PaymentGatewayScreenState();
}

class _PaymentGatewayScreenState extends State<PaymentGatewayScreen> {
  final AppointmentServices _services = AppointmentServices();
  late String _currentPayUrl;
  bool _isProcessing = false;
  String? _resultStatus; // 'paid' | 'failed'
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _currentPayUrl = widget.payUrl;
  }

  Future<void> _handleVerifyMockGateway({required bool simulateFailure}) async {
    setState(() {
      _isProcessing = true;
      _errorMessage = null;
    });

    try {
      final result = await _services.verifyGatewayCallbackUrl(
        payUrl: _currentPayUrl,
        simulateFailure: simulateFailure,
      );
      final status = result['status']?.toString() ?? 'paid';
      setState(() {
        _resultStatus = status;
        _isProcessing = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = getAppErrorMessage(e);
        _isProcessing = false;
      });
    }
  }

  Future<void> _handleRetryPayment() async {
    if (widget.paymentId == null || widget.paymentId!.isEmpty) return;

    setState(() {
      _isProcessing = true;
      _errorMessage = null;
    });

    try {
      final payment = await _services.startOnlinePayment(
        paymentId: widget.paymentId!,
      );
      setState(() {
        if (payment.payUrl != null && payment.payUrl!.isNotEmpty) {
          _currentPayUrl = payment.payUrl!;
        }
        _resultStatus = null;
        _isProcessing = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = getAppErrorMessage(e);
        _isProcessing = false;
      });
    }
  }

  Future<void> _openInExternalBrowser() async {
    final uri = Uri.tryParse(_currentPayUrl);
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: cs.surfaceContainerLowest,
        elevation: 0,
        title: Text(
          'payment.gateway_title'.tr(),
          style: textTheme.headlineMedium?.copyWith(
            fontSize: 16.5.sp,
            fontWeight: FontWeight.w700,
            color: cs.onSurface,
          ),
        ),
        leading: IconButton(
          icon: Icon(Icons.close_rounded, color: cs.onSurface),
          onPressed: () => Navigator.of(context).pop(_resultStatus == 'paid'),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(20.r),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // کارت خلاصه تراکنش
              Container(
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
                      child: Divider(height: 1, color: AppColors.text200Light),
                    ),
                    if (widget.doctorName != null) ...[
                      _buildInfoRow(
                        context,
                        label: 'payment.doctor_label'.tr(),
                        value: widget.doctorName!,
                      ),
                      SizedBox(height: 8.h),
                    ],
                    if (widget.offeringTitle != null) ...[
                      _buildInfoRow(
                        context,
                        label: 'payment.service_type_label'.tr(),
                        value: widget.offeringTitle!,
                      ),
                      SizedBox(height: 8.h),
                    ],
                    if (widget.amountText != null)
                      _buildInfoRow(
                        context,
                        label: 'booking.payable_amount'.tr(),
                        value: '${widget.amountText} ${'toman'.tr()}',
                        isBold: true,
                      ),
                  ],
                ),
              ),
              SizedBox(height: 20.h),

              if (_errorMessage != null) ...[
                Container(
                  padding: EdgeInsets.all(12.r),
                  decoration: BoxDecoration(
                    color: AppColors.statusCancelledBg,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Text(
                    _errorMessage!,
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.statusCancelledFg,
                    ),
                  ),
                ),
                SizedBox(height: 16.h),
              ],

              // وضعیت نتیجه پرداخت
              if (_resultStatus == 'paid')
                _buildResultCard(
                  context,
                  isSuccess: true,
                  title: 'payment.success_title'.tr(),
                  subtitle: 'payment.success_subtitle'.tr(),
                )
              else if (_resultStatus == 'failed')
                _buildResultCard(
                  context,
                  isSuccess: false,
                  title: 'payment.failed_title'.tr(),
                  subtitle: 'payment.failed_subtitle'.tr(),
                )
              else ...[
                Container(
                  padding: EdgeInsets.all(14.r),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Text(
                    'payment.mock_notice'.tr(),
                    style: textTheme.bodySmall?.copyWith(
                      color: cs.onSurfaceVariant,
                      height: 1.6,
                    ),
                  ),
                ),
              ],

              const Spacer(),

              if (_isProcessing)
                const Center(child: CircularProgressIndicator())
              else if (_resultStatus == 'paid')
                SizedBox(
                  height: 48.h,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary500,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                    child: Text('payment.back_to_appointments_btn'.tr()),
                  ),
                )
              else if (_resultStatus == 'failed')
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (widget.paymentId != null)
                      SizedBox(
                        height: 48.h,
                        child: ElevatedButton.icon(
                          onPressed: _handleRetryPayment,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary500,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                          ),
                          icon: const Icon(Icons.refresh_rounded),
                          label: Text('payment.retry_payment_btn'.tr()),
                        ),
                      ),
                    SizedBox(height: 10.h),
                    SizedBox(
                      height: 46.h,
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        child: Text('back'.tr()),
                      ),
                    ),
                  ],
                )
              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: 48.h,
                      child: ElevatedButton.icon(
                        onPressed: () =>
                            _handleVerifyMockGateway(simulateFailure: false),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary500,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                        ),
                        icon: const Icon(Icons.check_circle_outline_rounded),
                        label: Text('payment.confirm_online_payment_btn'.tr()),
                      ),
                    ),
                    SizedBox(height: 10.h),
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 46.h,
                            child: OutlinedButton.icon(
                              onPressed: () => _handleVerifyMockGateway(
                                simulateFailure: true,
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.statusCancelledFg,
                                side: const BorderSide(
                                  color: AppColors.statusCancelledFg,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                              ),
                              icon: const Icon(Icons.cancel_outlined),
                              label: Text('payment.simulate_error_btn'.tr()),
                            ),
                          ),
                        ),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: SizedBox(
                            height: 46.h,
                            child: OutlinedButton.icon(
                              onPressed: _openInExternalBrowser,
                              style: OutlinedButton.styleFrom(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                              ),
                              icon: const Icon(Icons.open_in_new_rounded),
                              label: Text('payment.open_in_browser_btn'.tr()),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    BuildContext context, {
    required String label,
    required String value,
    bool isBold = false,
  }) {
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

  Widget _buildResultCard(
    BuildContext context, {
    required bool isSuccess,
    required String title,
    required String subtitle,
  }) {
    final textTheme = Theme.of(context).textTheme;
    final bgColor = isSuccess
        ? AppColors.statusConfirmedBg
        : AppColors.statusCancelledBg;
    final fgColor = isSuccess
        ? AppColors.statusConfirmedFg
        : AppColors.statusCancelledFg;
    final cs = Theme.of(context).colorScheme;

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
