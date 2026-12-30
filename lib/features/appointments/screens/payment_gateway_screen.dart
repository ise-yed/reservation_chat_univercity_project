import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:reservation_chat_univercity_project/core/payments/zarinpal_callback_handler.dart';
import 'package:reservation_chat_univercity_project/core/themes/app_colors.dart';
import 'package:reservation_chat_univercity_project/core/utils/app_error.dart';
import 'package:reservation_chat_univercity_project/features/appointments/service/appointment_service.dart';
import 'package:reservation_chat_univercity_project/features/appointments/service/model/appointment_models.dart';
import 'package:reservation_chat_univercity_project/features/appointments/widgets/payment_gateway_widgets.dart';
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

class _PaymentGatewayScreenState extends State<PaymentGatewayScreen>
    with WidgetsBindingObserver {
  final AppointmentServices _services = AppointmentServices();
  StreamSubscription<PaymentCallbackResult>? _callbackSub;

  late String _currentPayUrl;
  bool _isProcessing = false;
  bool _waitingForGatewayReturn = false;
  String? _resultStatus; // 'paid' | 'failed'
  String? _refId;
  String? _errorMessage;

  bool get _isMockGateway => _currentPayUrl.contains('/callback/');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _currentPayUrl = widget.payUrl;

    _callbackSub = ZarinpalCallbackHandler.instance.onPaymentResult.listen(
      _onDeepLinkResult,
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _callbackSub?.cancel();
    super.dispose();
  }

  void _onDeepLinkResult(PaymentCallbackResult result) {
    if (!mounted) return;
    if (widget.paymentId != null &&
        result.paymentId != null &&
        result.paymentId != widget.paymentId) {
      return;
    }
    setState(() {
      _waitingForGatewayReturn = false;
      _isProcessing = false;
      _errorMessage = null;
      _resultStatus = result.status;
      _refId = result.refId;
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        _waitingForGatewayReturn &&
        _resultStatus == null) {
      // فرصت کوتاه تا اگر Deep Link در راه است اول آن برسد؛ در غیر این صورت از سرور استعلام می‌گیریم
      Future<void>.delayed(const Duration(milliseconds: 500), () {
        if (mounted && _waitingForGatewayReturn && _resultStatus == null) {
          _syncPaymentStatusFromServer();
        }
      });
    }
  }

  Future<void> _syncPaymentStatusFromServer() async {
    if (widget.paymentId == null || widget.paymentId!.isEmpty) return;

    setState(() {
      _isProcessing = true;
      _errorMessage = null;
    });

    try {
      final payment = await _services.getPaymentDetail(
        paymentId: widget.paymentId!,
      );
      if (!mounted) return;

      if (payment.status == PaymentStatusType.paid) {
        setState(() {
          _resultStatus = 'paid';
          _waitingForGatewayReturn = false;
          _isProcessing = false;
        });
      } else if (payment.status == PaymentStatusType.failed ||
          payment.status == PaymentStatusType.cancelled) {
        setState(() {
          _resultStatus = 'failed';
          _waitingForGatewayReturn = false;
          _isProcessing = false;
        });
      } else {
        // هنوز در حالت pending است (مثلاً کاربر قبل از تکمیل پرداخت از مرورگر برگشته)
        setState(() {
          _isProcessing = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = getAppErrorMessage(e);
        _isProcessing = false;
      });
    }
  }

  Future<void> _openInExternalBrowser() async {
    final uri = Uri.tryParse(_currentPayUrl);
    if (uri == null) return;

    setState(() {
      _errorMessage = null;
      _waitingForGatewayReturn = true;
    });

    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);

    if (!launched && mounted) {
      setState(() {
        _waitingForGatewayReturn = false;
        _errorMessage = 'payment.open_browser_failed'.tr();
      });
    }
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
      if (!mounted) return;
      final status = result['status']?.toString() ?? 'paid';
      setState(() {
        _resultStatus = status;
        _isProcessing = false;
      });
    } catch (e) {
      if (!mounted) return;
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
      if (!mounted) return;
      setState(() {
        if (payment.payUrl != null && payment.payUrl!.isNotEmpty) {
          _currentPayUrl = payment.payUrl!;
        }
        _resultStatus = null;
        _refId = null;
        _waitingForGatewayReturn = false;
        _isProcessing = false;
      });

      if (!_isMockGateway) {
        await _openInExternalBrowser();
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = getAppErrorMessage(e);
        _isProcessing = false;
      });
    }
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
              PaymentTransactionSummaryCard(
                doctorName: widget.doctorName,
                offeringTitle: widget.offeringTitle,
                amountText: widget.amountText,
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
              if (_resultStatus == 'paid')
                PaymentResultCard(
                  isSuccess: true,
                  title: 'payment.success_title'.tr(),
                  subtitle: _refId != null
                      ? '${'payment.success_subtitle'.tr()}\n${'payment.ref_id_label'.tr()}: $_refId'
                      : 'payment.success_subtitle'.tr(),
                )
              else if (_resultStatus == 'failed')
                PaymentResultCard(
                  isSuccess: false,
                  title: 'payment.failed_title'.tr(),
                  subtitle: 'payment.failed_subtitle'.tr(),
                )
              else
                Container(
                  padding: EdgeInsets.all(14.r),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Text(
                    _isMockGateway
                        ? 'payment.mock_notice'.tr()
                        : 'payment.zarinpal_notice'.tr(),
                    style: textTheme.bodySmall?.copyWith(
                      color: cs.onSurfaceVariant,
                      height: 1.6,
                    ),
                  ),
                ),
              const Spacer(),
              _buildBottomActions(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomActions() {
    if (_isProcessing) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_resultStatus == 'paid') {
      return SizedBox(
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
      );
    }

    if (_resultStatus == 'failed') {
      return Column(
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
      );
    }

    // حالت درگاه واقعی / سندباکس زرین‌پال
    if (!_isMockGateway) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 48.h,
            child: ElevatedButton.icon(
              onPressed: _openInExternalBrowser,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary500,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              icon: const Icon(Icons.open_in_new_rounded),
              label: Text('payment.go_to_zarinpal_btn'.tr()),
            ),
          ),
          if (_waitingForGatewayReturn && widget.paymentId != null) ...[
            SizedBox(height: 10.h),
            SizedBox(
              height: 46.h,
              child: OutlinedButton.icon(
                onPressed: _syncPaymentStatusFromServer,
                style: OutlinedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                icon: const Icon(Icons.sync_rounded),
                label: Text('payment.check_status_btn'.tr()),
              ),
            ),
          ],
        ],
      );
    }

    // حالت MockGateway (برای تست آفلاین)
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 48.h,
          child: ElevatedButton.icon(
            onPressed: () => _handleVerifyMockGateway(simulateFailure: false),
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
                  onPressed: () =>
                      _handleVerifyMockGateway(simulateFailure: true),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.statusCancelledFg,
                    side: const BorderSide(color: AppColors.statusCancelledFg),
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
    );
  }
}
