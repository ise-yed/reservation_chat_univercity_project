import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:reservation_chat_univercity_project/core/utils/navigator.dart';
import 'package:reservation_chat_univercity_project/core/utils/snakbar.dart';
import 'package:reservation_chat_univercity_project/core/widgets/main_button.dart';
import 'package:reservation_chat_univercity_project/core/widgets/main_textfield.dart';
import 'package:reservation_chat_univercity_project/features/auth/bloc/auth_bloc.dart';
import 'package:reservation_chat_univercity_project/features/auth/screens/change_password.dart';
import 'package:reservation_chat_univercity_project/features/auth/widgets/auth_shared_widgets.dart';
import 'package:reservation_chat_univercity_project/features/auth/widgets/back_button.dart';
import 'package:toastification/toastification.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final Map<String, String> _fieldErrors = {};

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _fieldErrors.clear());
    context.read<AuthBloc>().add(
      ForgetPasswordRequestEvent(email: _emailController.text.trim()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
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
                SizedBox(height: 82.h),
                Text('forgot_password_title'.tr(), style: textTheme.bodyLarge),
                SizedBox(height: 17.h),
                Text(
                  'enter_phone_or_username_to_create_new_password'.tr(),
                  style: textTheme.bodySmall,
                ),
                SizedBox(height: 33.h),
                CoreTextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  hint: 'email'.tr(),
                  errorText: _fieldErrors['email'],
                  onChanged: (_) {
                    if (_fieldErrors.containsKey('email')) {
                      setState(() => _fieldErrors.remove('email'));
                    }
                  },
                  validator: (String? e) => (e == null || e.trim().isEmpty)
                      ? tr('required.email')
                      : null,
                ),
                const Spacer(),
                BlocConsumer<AuthBloc, AuthState>(
                  buildWhen: (_, current) =>
                      current is ForgetPasswordRequestLoading ||
                      current is ForgetPasswordRequestSuccess ||
                      current is ForgetPasswordRequestError,
                  listener: (context, state) {
                    if (ModalRoute.of(context)?.isCurrent != true) return;

                    if (state is ForgetPasswordRequestSuccess) {
                      showCustomSnackBar(
                        context: context,
                        title: 'success'.tr(),
                        content: state.message,
                        status: ToastificationType.success,
                      );
                      goScreen(
                        context: context,
                        screen: ChangePasswordScreen(
                          email: _emailController.text.trim(),
                          isReset: true,
                        ),
                      );
                    } else if (state is ForgetPasswordRequestError) {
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
                    return CustomElevatedButton(
                      loading: state is ForgetPasswordRequestLoading,
                      onTap: _submit,
                      text: 'get_verification_code'.tr(),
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
