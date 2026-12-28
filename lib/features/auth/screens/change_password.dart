import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:reservation_chat_univercity_project/core/constants/app_setting.dart';
import 'package:reservation_chat_univercity_project/core/utils/navigator.dart';
import 'package:reservation_chat_univercity_project/core/utils/snakbar.dart';
import 'package:reservation_chat_univercity_project/core/widgets/main_button.dart';
import 'package:reservation_chat_univercity_project/core/widgets/main_textfield.dart';
import 'package:reservation_chat_univercity_project/features/auth/bloc/auth_bloc.dart';
import 'package:reservation_chat_univercity_project/features/auth/screens/login.dart';
import 'package:reservation_chat_univercity_project/features/auth/widgets/auth_otp_countdown.dart';
import 'package:reservation_chat_univercity_project/features/auth/widgets/auth_shared_widgets.dart';
import 'package:reservation_chat_univercity_project/features/auth/widgets/back_button.dart';
import 'package:toastification/toastification.dart';

class ChangePasswordScreen extends StatefulWidget {
  final bool isReset;
  final String? email;
  final String? code;

  const ChangePasswordScreen({
    super.key,
    required this.isReset,
    this.email,
    this.code,
  });

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _currentPassController;
  late final TextEditingController _codeController;
  late final TextEditingController _passController;
  late final TextEditingController _rePassController;
  final Map<String, String> _fieldErrors = {};

  String get _targetEmail => widget.email ?? currentUserModel.email ?? '';

  @override
  void initState() {
    super.initState();
    _currentPassController = TextEditingController();
    _codeController = TextEditingController(text: widget.code ?? '');
    _passController = TextEditingController();
    _rePassController = TextEditingController();

    // در حالت تغییر رمز (کاربر لاگین‌شده) اگر کدی از قبل نباشد، هنگام ورود به صفحه OTP ارسال می‌شود
    if (!widget.isReset && _codeController.text.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        context.read<AuthBloc>().add(const ChangePasswordRequestEvent());
      });
    }
  }

  @override
  void dispose() {
    _currentPassController.dispose();
    _codeController.dispose();
    _passController.dispose();
    _rePassController.dispose();
    super.dispose();
  }

  void _clearFieldError(String key) {
    if (_fieldErrors.containsKey(key)) {
      setState(() => _fieldErrors.remove(key));
    }
  }

  void _resendOtp() {
    if (widget.isReset) {
      final email = widget.email ?? '';
      if (email.isNotEmpty) {
        context.read<AuthBloc>().add(ForgetPasswordRequestEvent(email: email));
      }
    } else {
      context.read<AuthBloc>().add(const ChangePasswordRequestEvent());
    }
  }

  void _handleErrors(Map<String, dynamic>? rawErrors, String message) {
    final parsed = parseAuthFieldErrors(rawErrors, joinMultiple: true);
    if (parsed.isNotEmpty) {
      setState(() {
        parsed.forEach((key, errText) {
          if (key == 'code') {
            _fieldErrors['code'] = errText.isNotEmpty
                ? errText
                : 'invalid_otp_error'.tr();
          } else if (key == 'non_field_errors' || key == 'detail') {
            if (errText.contains('رمز') ||
                errText.toLowerCase().contains('password')) {
              _fieldErrors['new_password'] = errText;
            } else {
              _fieldErrors['non_field_errors'] = errText;
            }
          } else {
            _fieldErrors[key] = errText;
          }
        });
      });
    }

    if (message.toLowerCase().contains('code') ||
        message.toLowerCase().contains('otp') ||
        message.contains('کد')) {
      setState(() => _fieldErrors['code'] = message);
    }

    if (message.isNotEmpty) {
      showCustomSnackBar(
        context: context,
        title: 'error_title'.tr(),
        content: message,
        status: ToastificationType.error,
      );
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    if (_passController.text != _rePassController.text) {
      showCustomSnackBar(
        context: context,
        title: 'error_title'.tr(),
        content: 'pass_and_repass_error'.tr(),
        status: ToastificationType.error,
      );
      return;
    }

    setState(() => _fieldErrors.clear());

    if (widget.isReset) {
      context.read<AuthBloc>().add(
        ForgetPasswordVerifyEvent(
          email: _targetEmail,
          code: _codeController.text.trim(),
          newPassword: _passController.text,
          newPasswordConfirm: _rePassController.text,
        ),
      );
    } else {
      context.read<AuthBloc>().add(
        ChangePasswordEvent(
          currentPassword: _currentPassController.text,
          code: _codeController.text.trim(),
          newPassword: _passController.text,
          newPasswordConfirm: _rePassController.text,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.only(
            left: 24.w,
            right: 24.w,
            bottom: 28.h,
            top: 26.h,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AuthBackButton(onPressed: () => Navigator.pop(context)),
                SizedBox(height: 36.h),
                Text(
                  widget.isReset
                      ? 'forgot_password_title'.tr()
                      : 'change_password_title'.tr(),
                  style: textTheme.bodyLarge?.copyWith(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 10.h),
                Text(
                  _targetEmail.isNotEmpty
                      ? '${'enter_code_part1'.tr()} $_targetEmail'
                      : 'set_a_secure_password'.tr(),
                  style: textTheme.bodySmall?.copyWith(
                    fontSize: 12.5.sp,
                    color: cs.onSurfaceVariant.withValues(alpha: 0.8),
                  ),
                ),
                SizedBox(height: 28.h),
                if (!widget.isReset) ...[
                  CoreTextField(
                    controller: _currentPassController,
                    obscure: true,
                    hint: 'current_password'.tr(),
                    errorText: _fieldErrors['current_password'],
                    onChanged: (_) => _clearFieldError('current_password'),
                    suffix: const AuthFieldSvgIcon('assets/icons/lock.svg'),
                    validator: (String? e) => (e == null || e.trim().isEmpty)
                        ? tr('required.password')
                        : null,
                  ),
                  SizedBox(height: 14.h),
                ],
                CoreTextField(
                  controller: _codeController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(6),
                  ],
                  hint: 'code_hint'.tr(),
                  errorText: _fieldErrors['code'],
                  onChanged: (_) => _clearFieldError('code'),
                  suffix: const AuthFieldSvgIcon(
                    'assets/icons/chat.svg',
                    width: 22,
                    height: 22,
                  ),
                  validator: (String? e) {
                    if (e == null || e.trim().isEmpty) {
                      return tr('required.otp_code');
                    }
                    if (e.trim().length != 6) {
                      return 'code_hint'.tr();
                    }
                    return null;
                  },
                ),
                SizedBox(height: 8.h),
                AuthOtpCountdownRow(onResend: _resendOtp),
                SizedBox(height: 14.h),
                CoreTextField(
                  controller: _passController,
                  obscure: true,
                  hint: 'new_password_hint'.tr(),
                  errorText: _fieldErrors['new_password'],
                  onChanged: (_) => _clearFieldError('new_password'),
                  suffix: const AuthFieldSvgIcon('assets/icons/lock.svg'),
                  validator: (String? e) {
                    if (e == null || e.trim().isEmpty) {
                      return tr('required.password');
                    }
                    if (e.trim().length < 8) {
                      return 'کلمه عبور باید حداقل ۸ کاراکتر باشد';
                    }
                    return null;
                  },
                ),
                SizedBox(height: 14.h),
                CoreTextField(
                  controller: _rePassController,
                  obscure: true,
                  hint: 'rePassword_hint'.tr(),
                  errorText: _fieldErrors['new_password_confirm'],
                  onChanged: (_) => _clearFieldError('new_password_confirm'),
                  suffix: const AuthFieldSvgIcon('assets/icons/lock.svg'),
                  validator: (String? e) => (e == null || e.trim().isEmpty)
                      ? tr('required.re_password')
                      : null,
                ),
                SizedBox(height: 36.h),
                BlocConsumer<AuthBloc, AuthState>(
                  buildWhen: (_, current) =>
                      current is ChangePasswordLoading ||
                      current is ChangePasswordSuccess ||
                      current is ChangePasswordError ||
                      current is ForgetPasswordVerifyLoading ||
                      current is ForgetPasswordVerifySuccess ||
                      current is ForgetPasswordVerifyError ||
                      current is ChangePasswordRequestSuccess ||
                      current is ForgetPasswordRequestSuccess,
                  listener: (context, state) {
                    if (ModalRoute.of(context)?.isCurrent != true) return;

                    if (state is ChangePasswordRequestSuccess ||
                        state is ForgetPasswordRequestSuccess) {
                      showCustomSnackBar(
                        context: context,
                        title: 'success'.tr(),
                        content: 'otp_sent'.tr(),
                        status: ToastificationType.success,
                      );
                    } else if (state is ChangePasswordSuccess ||
                        state is ForgetPasswordVerifySuccess) {
                      showCustomSnackBar(
                        context: context,
                        title: 'success'.tr(),
                        content: 'change_password_success'.tr(),
                        status: ToastificationType.success,
                      );
                      if (widget.isReset) {
                        goScreen(
                          context: context,
                          screen: const LoginScreen(),
                          closeAllScreen: true,
                        );
                      } else {
                        Navigator.pop(context);
                      }
                    } else if (state is ChangePasswordError) {
                      _handleErrors(state.fieldErrors, state.message);
                    } else if (state is ForgetPasswordVerifyError) {
                      _handleErrors(state.fieldErrors, state.message);
                    } else if (state is ChangePasswordRequestError) {
                      _handleErrors(state.fieldErrors, state.message);
                    } else if (state is ForgetPasswordRequestError) {
                      _handleErrors(state.fieldErrors, state.message);
                    }
                  },
                  builder: (context, state) {
                    final isLoading =
                        state is ChangePasswordLoading ||
                        state is ForgetPasswordVerifyLoading;
                    return CustomElevatedButton(
                      loading: isLoading,
                      onTap: _submit,
                      text: 'change_password'.tr(),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
