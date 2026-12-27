import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart' as ui;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:reservation_chat_univercity_project/core/themes/app_colors.dart';
import 'package:reservation_chat_univercity_project/core/utils/snakbar.dart';
import 'package:reservation_chat_univercity_project/core/widgets/format_reminder_date.dart';
import 'package:reservation_chat_univercity_project/core/widgets/global_error_section.dart';
import 'package:reservation_chat_univercity_project/core/widgets/global_loading_section.dart';
import 'package:reservation_chat_univercity_project/features/support/bloc/support_bloc.dart';
import 'package:reservation_chat_univercity_project/features/support/models/support_ticket_model.dart';
import 'package:toastification/toastification.dart';

class TicketDetailScreen extends StatefulWidget {
  final String ticketId;

  const TicketDetailScreen({super.key, required this.ticketId});

  @override
  State<TicketDetailScreen> createState() => _TicketDetailScreenState();
}

class _TicketDetailScreenState extends State<TicketDetailScreen>
    with WidgetsBindingObserver {
  final TextEditingController _replyController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  Timer? _pollingTimer;
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Initial fetch
    context.read<SupportBloc>().add(LoadTicketDetailEvent(widget.ticketId));
    _startPolling();
  }

  void _startPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(const Duration(minutes: 15), (_) {
      if (mounted) {
        context.read<SupportBloc>().add(
          RefreshTicketDetailEvent(widget.ticketId),
        );
      }
    });
  }

  void _stopPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = null;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _startPolling();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      _stopPolling();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _stopPolling();
    _replyController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _sendReply() {
    final text = _replyController.text.trim();
    if (text.isEmpty || _isSending) return;

    setState(() => _isSending = true);
    context.read<SupportBloc>().add(
      SendReplyEvent(ticketId: widget.ticketId, body: text),
    );
    _replyController.clear();
  }

  void _confirmCloseTicket() {
    final theme = Theme.of(context);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: theme.colorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.r),
        ),
        title: Text(
          'ticket.close_ticket'.tr(),
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          'ticket.close_ticket_confirm'.tr(),
          style: theme.textTheme.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              'cancel'.tr(),
              style: TextStyle(color: theme.colorScheme.onSecondary),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.subtextRed,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
            onPressed: () {
              Navigator.of(ctx).pop();
              context.read<SupportBloc>().add(
                CloseTicketEvent(widget.ticketId),
              );
            },
            child: Text(
              'ticket.close_ticket'.tr(),
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    Color bg;
    Color fg;
    String label;

    switch (status) {
      case 'answered':
        bg = AppColors.primary400.withValues(alpha: 0.15);
        fg = AppColors.primary400;
        label = 'ticket.status_answered'.tr();
        break;
      case 'closed':
        bg = Colors.grey.withValues(alpha: 0.2);
        fg = Colors.grey.shade600;
        label = 'ticket.status_closed'.tr();
        break;
      case 'open':
      default:
        bg = Colors.amber.withValues(alpha: 0.15);
        fg = Colors.amber.shade800;
        label = 'ticket.status_open'.tr();
        break;
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: fg,
          fontSize: 12.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isRTL = Directionality.of(context) == ui.TextDirection.rtl;
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(64.h),
        child: SafeArea(
          child: BlocBuilder<SupportBloc, SupportState>(
            builder: (context, state) {
              String subject = 'ticket.my_tickets'.tr();
              String status = 'open';
              bool canClose = false;

              if (state is TicketDetailLoadedState) {
                subject = state.ticket.subject;
                status = state.ticket.status;
                canClose = !state.ticket.isClosed;
              }

              return Container(
                height: 64.h,
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  border: Border(
                    bottom: BorderSide(
                      color: theme.colorScheme.shadow.withValues(alpha: 0.3),
                      width: 1,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        // Refresh parent ticket list when leaving
                        context.read<SupportBloc>().add(LoadTicketsEvent());
                        Navigator.of(context).pop();
                      },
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
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            subject,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: 2.h),
                          _buildStatusChip(status),
                        ],
                      ),
                    ),
                    if (canClose)
                      IconButton(
                        tooltip: 'ticket.close_ticket'.tr(),
                        icon: const Icon(
                          Icons.check_circle_outline,
                          color: AppColors.subtextRed,
                          size: 24,
                        ),
                        onPressed: _confirmCloseTicket,
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
      body: BlocConsumer<SupportBloc, SupportState>(
        listener: (context, state) {
          if (state is SendReplySuccessState) {
            setState(() => _isSending = false);
            _scrollToBottom();
          } else if (state is SendReplyErrorState) {
            setState(() => _isSending = false);
            showCustomSnackBar(
              context: context,
              title: 'ticket.reply'.tr(),
              content: state.message,
              status: ToastificationType.error,
            );
          } else if (state is CloseTicketSuccessState) {
            showCustomSnackBar(
              context: context,
              title: 'ticket.close_ticket'.tr(),
              content: 'ticket.close_success'.tr(),
              status: ToastificationType.success,
            );
          } else if (state is TicketDetailLoadedState && !state.silent) {
            _scrollToBottom();
          }
        },
        builder: (context, state) {
          if (state is TicketDetailLoadingState) {
            return Center(child: GlobalLoadingSection());
          }

          if (state is TicketDetailErrorState) {
            return Center(
              child: GlobalErrorSection(
                message: state.message,
                onRetry: () {
                  context.read<SupportBloc>().add(
                    LoadTicketDetailEvent(widget.ticketId),
                  );
                },
              ),
            );
          }

          SupportTicket? ticket;
          if (state is TicketDetailLoadedState) {
            ticket = state.ticket;
          }

          if (ticket == null) {
            return const SizedBox.shrink();
          }

          return Column(
            children: [
              // Notice if ticket is closed
              if (ticket.isClosed)
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 10.h,
                  ),
                  color: Colors.amber.withValues(alpha: 0.12),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        size: 18.r,
                        color: Colors.amber.shade800,
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: Text(
                          'ticket.ticket_closed_notice'.tr(),
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: Colors.amber.shade900,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              // Messages list
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 16.h,
                  ),
                  itemCount: ticket.messages.length,
                  itemBuilder: (context, index) {
                    final msg = ticket!.messages[index];
                    return _buildMessageBubble(msg, theme);
                  },
                ),
              ),

              // Bottom reply bar
              _buildReplyBar(theme),
            ],
          );
        },
      ),
    );
  }

  Widget _buildMessageBubble(SupportTicketMessage msg, ThemeData theme) {
    final bool isUser = msg.isUser;
    final dateInfo = formatReminderDateTime(msg.createdAt.toIso8601String());
    final dateStr = dateInfo['date'] ?? '';
    final timeStr = dateInfo['time'] ?? '';
    final timeDisplay = timeStr.isNotEmpty ? '$dateStr  $timeStr' : dateStr;

    return Padding(
      padding: EdgeInsets.only(bottom: 14.h),
      child: Column(
        crossAxisAlignment: isUser
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.end,
        children: [
          // Padding(
          //   padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
          //   child: Text(
          //     isUser ? 'ticket.you'.tr() : 'ticket.support_agent'.tr(),
          //     style: TextStyle(
          //       fontSize: 11.sp,
          //       fontWeight: FontWeight.w600,
          //       color: isUser
          //           ? theme.colorScheme.onSecondary
          //           : AppColors.primary400,
          //     ),
          //   ),
          // ),
          Container(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.78,
            ),
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
            decoration: BoxDecoration(
              color: isUser
                  ? theme.colorScheme.shadow
                  : AppColors.primary400.withValues(alpha: 0.12),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(16.r),
                topRight: Radius.circular(isUser ? 4.r : 16.r),
                bottomLeft: Radius.circular(isUser ? 16.r : 4.r),
                bottomRight: Radius.circular(16.r),
              ),
              border: Border.all(
                color: isUser
                    ? Colors.transparent
                    : AppColors.primary400.withValues(alpha: 0.25),
                width: 1,
              ),
            ),
            child: Text(
              msg.body,
              style: theme.textTheme.bodyMedium?.copyWith(
                height: 1.45,
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
          SizedBox(height: 3.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 6.w),
            child: Text(
              timeDisplay,
              style: TextStyle(
                fontSize: 10.sp,
                color: theme.colorScheme.onSecondary.withValues(alpha: 0.7),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReplyBar(ThemeData theme) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          top: BorderSide(
            color: theme.colorScheme.shadow.withValues(alpha: 0.4),
            width: 1,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: theme.colorScheme.shadow,
                  borderRadius: BorderRadius.circular(24.r),
                ),
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: TextField(
                  controller: _replyController,
                  maxLines: 4,
                  minLines: 1,
                  decoration: InputDecoration(
                    hintText: 'ticket.reply_hint'.tr(),
                    hintStyle: TextStyle(
                      fontSize: 13.5.sp,
                      color: theme.colorScheme.onSecondary,
                    ),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(vertical: 10.h),
                  ),
                ),
              ),
            ),
            SizedBox(width: 8.w),
            GestureDetector(
              onTap: _isSending ? null : _sendReply,
              child: Container(
                width: 44.r,
                height: 44.r,
                decoration: const BoxDecoration(
                  color: AppColors.primary400,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: _isSending
                      ? SizedBox(
                          width: 18.r,
                          height: 18.r,
                          child: const CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : const Icon(
                          Icons.send_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
