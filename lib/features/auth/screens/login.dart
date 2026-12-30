import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:reservation_chat_univercity_project/core/constants/app_constants.dart';
import 'package:reservation_chat_univercity_project/core/constants/app_setting.dart';
import 'package:reservation_chat_univercity_project/core/notifications/messaging_service.dart';
import 'package:reservation_chat_univercity_project/core/utils/navigator.dart';
import 'package:reservation_chat_univercity_project/core/utils/snakbar.dart';
import 'package:reservation_chat_univercity_project/core/widgets/main_button.dart';
import 'package:reservation_chat_univercity_project/core/widgets/main_textfield.dart';
import 'package:reservation_chat_univercity_project/features/auth/bloc/auth_bloc.dart';
import 'package:reservation_chat_univercity_project/features/auth/screens/forgot_password.dart';
import 'package:reservation_chat_univercity_project/features/auth/screens/register_screen.dart';
import 'package:reservation_chat_univercity_project/features/auth/widgets/auth_form_shell.dart';
import 'package:reservation_chat_univercity_project/features/auth/widgets/auth_shared_widgets.dart';
import 'package:reservation_chat_univercity_project/features/profile/screens/premium_policy_screen.dart';
import 'package:reservation_chat_univercity_project/features/root/root_screen.dart';
import 'package:toastification/toastification.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passController = TextEditingController();
  final Map<String, String> _fieldErrors = {};

  @override
  void dispose() {
    _emailController.dispose();
    _passController.dispose();
    super.dispose();
  }

  void _clearFieldError(String key) {
    if (_fieldErrors.containsKey(key)) {
      setState(() => _fieldErrors.remove(key));
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _fieldErrors.clear());
    context.read<AuthBloc>().add(
      LoginEvent(
        email: _emailController.text.trim(),
        password: _passController.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;

    return AuthScrollableShell(
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AuthBrandLogo(),
          SizedBox(height: 44.43.h),
          Text('login'.tr(), style: textTheme.bodyLarge),
          SizedBox(height: 17.h),
          AuthInlineLinkRow(
            promptText: 'dont_have_account'.tr(),
            actionText: 'sign_up'.tr(),
            onTap: () {
              goScreen(
                context: context,
                screen: const RegisterScreen(),
                closeAllScreen: true,
              );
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
              onChanged: (_) => _clearFieldError('email'),
              suffix: Icon(Icons.email_outlined, color: cs.tertiary),
              validator: (String? e) =>
                  (e == null || e.trim().isEmpty) ? tr('required.email') : null,
            ),
            SizedBox(height: 12.h),
            CoreTextField(
              controller: _passController,
              obscure: true,
              hint: 'password_hint'.tr(),
              errorText: _fieldErrors['password'],
              onChanged: (_) => _clearFieldError('password'),
              suffix: const AuthFieldSvgIcon('assets/icons/lock.svg'),
              validator: (String? e) => (e == null || e.trim().isEmpty)
                  ? tr('required.password')
                  : null,
            ),
            SizedBox(height: 14.h),
            AuthInlineLinkRow(
              promptText: 'forgot_password_question'.tr(),
              actionText: 'forgot_password'.tr(),
              onTap: () {
                goScreen(
                  context: context,
                  screen: const ForgotPasswordScreen(),
                );
              },
            ),
            SizedBox(height: 24.h),
            const Spacer(),
            SafeArea(
              top: false,
              minimum: EdgeInsets.only(bottom: 12.h),
              child: BlocConsumer<AuthBloc, AuthState>(
                buildWhen: (_, current) =>
                    current is LoginLoading ||
                    current is LoginSuccess ||
                    current is LoginError,
                listener: (context, state) async {
                  if (ModalRoute.of(context)?.isCurrent != true) return;

                  if (state is LoginSuccess) {
                    currentUserModel = state.user;
                    await prefs.setBool(AppConstants.isAppStarted, true);
                    final uid = currentUserModel.id;
                    if (uid != null && uid.isNotEmpty) {
                      MessagingService.instance.onLogin(uid);
                    }
                    if (!context.mounted) return;
                    goScreen(
                      context: context,
                      screen: const RootScreen(),
                      closeAllScreen: true,
                    );
                  } else if (state is LoginError) {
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
                        loading: state is LoginLoading,
                        onTap: _submit,
                        text: 'login'.tr(),
                      ),
                      SizedBox(height: 12.h),
                      AuthRulesNotice(
                        onRulesTap: () => goScreen(
                          context: context,
                          screen: const PremiumPolicyScreen(),
                        ),
                      ),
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
