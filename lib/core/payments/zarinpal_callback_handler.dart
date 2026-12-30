import 'dart:async';
import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:reservation_chat_univercity_project/core/constants/app_setting.dart';
import 'package:reservation_chat_univercity_project/core/payments/zarinpal_pending_store.dart';
import 'package:reservation_chat_univercity_project/core/utils/snakbar.dart';
import 'package:toastification/toastification.dart';

class PaymentCallbackResult {
  final String? paymentId;
  final String? appointmentId;
  final String status; // 'paid' | 'failed'
  final String? refId;

  const PaymentCallbackResult({
    this.paymentId,
    this.appointmentId,
    required this.status,
    this.refId,
  });

  bool get isPaid => status == 'paid';
}

class ZarinpalCallbackHandler {
  ZarinpalCallbackHandler._();
  static final ZarinpalCallbackHandler instance = ZarinpalCallbackHandler._();

  final StreamController<PaymentCallbackResult> _resultController =
      StreamController<PaymentCallbackResult>.broadcast();

  Stream<PaymentCallbackResult> get onPaymentResult => _resultController.stream;

  StreamSubscription<Uri>? _sub;
  bool _initialized = false;
  static const MethodChannel _channel = MethodChannel('deep_link');

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;

    if (!kIsWeb) {
      _channel.setMethodCallHandler((call) async {
        if (call.method == 'onNewIntent' && call.arguments is String) {
          final uri = Uri.tryParse(call.arguments as String);
          if (uri != null) {
            await handleUri(uri);
          }
        }
      });
    }

    if (kIsWeb) {
      await handleUri(Uri.base);
    }

    final appLinks = AppLinks();

    try {
      final initial = await appLinks.getInitialLink();
      if (initial != null) {
        await handleUri(initial);
      }
    } catch (_) {}

    _sub = appLinks.uriLinkStream.listen(
      (uri) async => await handleUri(uri),
      onError: (_) {},
    );
  }

  Future<void> dispose() async {
    await _sub?.cancel();
    _sub = null;
    _initialized = false;
  }

  Future<void> handleUri(Uri uri) async {
    final bool isPayment =
        ((uri.scheme == 'reservationchat' ||
                uri.scheme == 'reservation_chat_univercity_project') &&
            uri.host == 'payment') ||
        uri.path == '/payment';

    if (!isPayment) return;

    final rawStatus =
        (uri.queryParameters['status'] ?? uri.queryParameters['Status'] ?? '')
            .toLowerCase()
            .trim();

    final String? normalizedStatus = switch (rawStatus) {
      'paid' || 'success' || 'ok' => 'paid',
      'failed' || 'nok' || 'cancelled' => 'failed',
      _ => null,
    };
    if (normalizedStatus == null) return;

    final paymentId = uri.queryParameters['payment_id']?.trim();
    final appointmentId = uri.queryParameters['appointment_id']?.trim();
    final refId = uri.queryParameters['ref_id']?.trim();

    final dedupKey = '${paymentId ?? ''}:$normalizedStatus:${refId ?? ''}';
    final lastHandled = await ZarinpalPendingStore.readLastHandledRefId();
    if (dedupKey != ':$normalizedStatus:' && lastHandled == dedupKey) {
      return;
    }
    await ZarinpalPendingStore.saveLastHandledRefId(dedupKey);

    final result = PaymentCallbackResult(
      paymentId: paymentId,
      appointmentId: appointmentId,
      status: normalizedStatus,
      refId: (refId != null && refId.isNotEmpty) ? refId : null,
    );

    // اگر صفحه PaymentGatewayScreen باز است، نتیجه را مستقیم به آن تحویل بده
    if (_resultController.hasListener) {
      _resultController.add(result);
      return;
    }

    // اگر کاربر صفحه پرداخت را بسته بود، حداقل پیام نتیجه را نمایش بده
    final ctx = await _waitForNavigatorContext();
    if (ctx == null || !ctx.mounted) return;

    showCustomSnackBar(
      context: ctx,
      title: 'پرداخت',
      content: result.isPaid
          ? 'پرداخت شما با موفقیت تأیید شد.'
          : 'پرداخت ناموفق بود.',
      status: result.isPaid
          ? ToastificationType.success
          : ToastificationType.error,
    );
  }

  Future<BuildContext?> _waitForNavigatorContext() async {
    for (int i = 0; i < 40; i++) {
      final ctx = navigatorKey.currentContext;
      if (ctx != null) return ctx;
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    return null;
  }
}