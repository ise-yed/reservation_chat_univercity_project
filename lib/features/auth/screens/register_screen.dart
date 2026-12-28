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
import 'package:reservation_chat_univercity_project/features/auth/widgets/auth_form_shell.dart';
import 'package:reservation_chat_univercity_project/features/auth/widgets/auth_shared_widgets.dart';
import 'package:toastification/toastification.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passController = TextEditingController();
  final TextEditingController _rePassController = TextEditingController();
  final Map<String, String> _fieldErrors = {};

  @override
  void dispose() {
    _emailController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _passController.dispose();
    _rePassController.dispose();
    super.dispose();
  }

  void _clearFieldErrors(List<String> keys) {
    if (keys.any(_fieldErrors.containsKey)) {
      setState(() {
        for (final key in keys) {
          _fieldErrors.remove(key);
        }
      });
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _fieldErrors.clear());

    if (_passController.text != _rePassController.text) {
      showCustomSnackBar(
        context: context,
        title: 'error_title'.tr(),
        content: 'pass_and_repass_error'.tr(),
        status: ToastificationType.error,
      );
      return;
    }

    context.read<AuthBloc>().add(
      RegisterEvent(
        email: _emailController.text.trim(),
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        phoneNumber: _phoneController.text.trim(),
        password: _passController.text,
        passwordConfirm: _rePassController.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final Color mutedColor = !isThemeLight.value
        ? cs.onTertiary
        : cs.onSecondary;

    return AuthScrollableShell(
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AuthBrandLogo(),
          SizedBox(height: 44.h),
          Text('register'.tr(), style: textTheme.bodyLarge),
          SizedBox(height: 17.h),
          Text(
            'welcome'.tr(),
            style: textTheme.bodySmall?.copyWith(
              color: !isThemeLight.value
                  ? const Color(0xffCDCDCD)
                  : cs.onSecondary,
            ),
          ),
          SizedBox(height: 11.h),
          AuthInlineLinkRow(
            promptText: 'already_registered'.tr(),
            actionText: 'enter_to_account'.tr(),
            promptColor: mutedColor,
            onTap: () {
              goScreen(context: context, screen: const LoginScreen());
            },
          ),
          SizedBox(height: 33.h),
        ],
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            CoreTextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              hint: 'email'.tr(),
              errorText: _fieldErrors['email'],
              onChanged: (_) => _clearFieldErrors(['email']),
              suffix: Icon(Icons.email_outlined, color: cs.tertiary),
              validator: (String? e) =>
                  (e == null || e.trim().isEmpty) ? tr('required.email') : null,
            ),
            SizedBox(height: 12.h),
            Row(
              children: [
                Expanded(
                  child: CoreTextField(
                    controller: _firstNameController,
                    hint: 'first_name'.tr(),
                    errorText: _fieldErrors['first_name'],
                    onChanged: (_) => _clearFieldErrors(['first_name']),
                    validator: (String? e) => (e == null || e.trim().isEmpty)
                        ? tr('required.first_name')
                        : null,
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: CoreTextField(
                    controller: _lastNameController,
                    hint: 'last_name'.tr(),
                    errorText: _fieldErrors['last_name'],
                    onChanged: (_) => _clearFieldErrors(['last_name']),
                    validator: (String? e) => (e == null || e.trim().isEmpty)
                        ? tr('required.last_name')
                        : null,
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            CoreTextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(11),
              ],
              hint: 'phone_number'.tr(),
              errorText: _fieldErrors['phone_number'] ?? _fieldErrors['phone'],
              onChanged: (_) => _clearFieldErrors(['phone_number', 'phone']),
              suffix: const AuthFieldSvgIcon('assets/icons/call.svg'),
              validator: (String? e) =>
                  (e == null || e.trim().isEmpty) ? tr('required.phone') : null,
            ),
            SizedBox(height: 12.h),
            CoreTextField(
              controller: _passController,
              obscure: true,
              hint: 'password_hint'.tr(),
              errorText: _fieldErrors['password'],
              onChanged: (_) => _clearFieldErrors(['password']),
              suffix: const AuthFieldSvgIcon('assets/icons/lock.svg'),
              validator: (String? e) => (e == null || e.trim().isEmpty)
                  ? tr('required.password')
                  : null,
            ),
            SizedBox(height: 12.h),
            CoreTextField(
              controller: _rePassController,
              obscure: true,
              hint: 'rePassword_hint'.tr(),
              errorText:
                  _fieldErrors['password_confirm'] ??
                  _fieldErrors['passwordConfirm'] ??
                  _fieldErrors['re_password'],
              onChanged: (_) => _clearFieldErrors([
                'password_confirm',
                'passwordConfirm',
                're_password',
              ]),
              suffix: const AuthFieldSvgIcon('assets/icons/lock.svg'),
              validator: (String? e) => (e == null || e.trim().isEmpty)
                  ? tr('required.re_password')
                  : null,
            ),
            SizedBox(height: 24.h),
            const Spacer(),
            SafeArea(
              top: false,
              minimum: EdgeInsets.only(bottom: 12.h),
              child: BlocConsumer<AuthBloc, AuthState>(
                buildWhen: (_, current) =>
                    current is RegisterLoading ||
                    current is RegisterSuccess ||
                    current is RegisterError,
                listener: (context, state) {
                  if (ModalRoute.of(context)?.isCurrent != true) return;

                  if (state is RegisterSuccess) {
                    showCustomSnackBar(
                      context: context,
                      title: 'success_title'.tr(),
                      content: state.message,
                      status: ToastificationType.success,
                    );
                    goScreen(context: context, screen: const LoginScreen());
                  } else if (state is RegisterError) {
                    final parsed = parseAuthFieldErrors(state.fieldErrors);
                    if (parsed.isNotEmpty) {
                      setState(() => _fieldErrors.addAll(parsed));
                    }
                    if (state.message.isNotEmpty) {
                      showCustomSnackBar(
                        context: context,
                        title: 'error_title'.tr(),
                        content: state.message,
                        status: ToastificationType.error,
                      );
                    }
                  }
                },
                builder: (context, state) {
                  return Column(
                    children: [
                      CustomElevatedButton(
                        loading: state is RegisterLoading,
                        onTap: _submit,
                        text: 'register'.tr(),
                      ),
                      SizedBox(height: 12.h),
                      const AuthRulesNotice(),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
