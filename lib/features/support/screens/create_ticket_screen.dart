import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart' as ui;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:reservation_chat_univercity_project/core/themes/app_colors.dart';
import 'package:reservation_chat_univercity_project/core/utils/snakbar.dart';
import 'package:reservation_chat_univercity_project/core/widgets/reminders_appbar_widget.dart';
import 'package:reservation_chat_univercity_project/features/support/bloc/support_bloc.dart';
import 'package:reservation_chat_univercity_project/features/support/screens/ticket_detail_screen.dart';
import 'package:toastification/toastification.dart';

class CreateTicketScreen extends StatefulWidget {
  const CreateTicketScreen({super.key});

  @override
  State<CreateTicketScreen> createState() => _CreateTicketScreenState();
}

class _CreateTicketScreenState extends State<CreateTicketScreen> {
  final _formKey = GlobalKey<FormState>();
  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();

  @override
  void dispose() {
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final subject = _subjectController.text.trim();
    final message = _messageController.text.trim();
    context.read<SupportBloc>().add(
      CreateTicketEvent(subject: subject, message: message),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isRTL = Directionality.of(context) == ui.TextDirection.rtl;
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: SafeArea(
        child: BlocConsumer<SupportBloc, SupportState>(
          listener: (context, state) {
            if (state is CreateTicketSuccessState) {
              showCustomSnackBar(
                context: context,
                title: 'ticket.new_ticket'.tr(),
                content: 'ticket.create_success'.tr(),
                status: ToastificationType.success,
              );
              // Refresh ticket list in background
              context.read<SupportBloc>().add(LoadTicketsEvent());
              // Replace with ticket detail screen
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder: (_) => TicketDetailScreen(ticketId: state.ticket.id),
                ),
              );
            } else if (state is CreateTicketErrorState) {
              showCustomSnackBar(
                context: context,
                title: 'ticket.new_ticket'.tr(),
                content: state.message,
                status: ToastificationType.error,
              );
            }
          },
          builder: (context, state) {
            final isLoading = state is CreateTicketLoadingState;

            return Column(
              children: [
                RemindersAppbarWidget(
                  title: 'ticket.new_ticket'.tr(),
                  leadingIcon: GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: RotatedBox(
                      quarterTurns: isRTL ? 0 : 2,
                      child: SvgPicture.asset(
                        'assets/icons/arrow-right.svg',
                        width: 24.w,
                        height: 24.h,
                        colorFilter: ColorFilter.mode(
                          theme.colorScheme.onSurface,
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: 24.w,
                      vertical: 16.h,
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ticket.subject'.tr(),
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 8.h),
                          TextFormField(
                            controller: _subjectController,
                            textInputAction: TextInputAction.next,
                            decoration: InputDecoration(
                              hintText: 'ticket.subject_hint'.tr(),
                              hintStyle: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSecondary,
                              ),
                              filled: true,
                              fillColor: theme.colorScheme.shadow,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16.r),
                                borderSide: BorderSide.none,
                              ),
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 16.w,
                                vertical: 14.h,
                              ),
                            ),
                            validator: (val) {
                              if (val == null || val.trim().isEmpty) {
                                return 'ticket.subject_required'.tr();
                              }
                              if (val.trim().length < 3) {
                                return 'ticket.subject_min_length'.tr();
                              }
                              return null;
                            },
                          ),
                          SizedBox(height: 20.h),
                          Text(
                            'ticket.message'.tr(),
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 8.h),
                          TextFormField(
                            controller: _messageController,
                            maxLines: 6,
                            minLines: 4,
                            textInputAction: TextInputAction.newline,
                            decoration: InputDecoration(
                              hintText: 'ticket.message_hint'.tr(),
                              hintStyle: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSecondary,
                              ),
                              filled: true,
                              fillColor: theme.colorScheme.shadow,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16.r),
                                borderSide: BorderSide.none,
                              ),
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 16.w,
                                vertical: 14.h,
                              ),
                            ),
                            validator: (val) {
                              if (val == null || val.trim().isEmpty) {
                                return 'ticket.message_required'.tr();
                              }
                              return null;
                            },
                          ),
                          SizedBox(height: 32.h),
                          SizedBox(
                            width: double.infinity,
                            height: 52.h,
                            child: ElevatedButton(
                              onPressed: isLoading ? null : _submit,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary400,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16.r),
                                ),
                              ),
                              child: isLoading
                                  ? SizedBox(
                                      width: 22.w,
                                      height: 22.h,
                                      child: const CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                              Colors.white,
                                            ),
                                      ),
                                    )
                                  : Text(
                                      'ticket.send'.tr(),
                                      style: theme.textTheme.titleMedium
                                          ?.copyWith(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
