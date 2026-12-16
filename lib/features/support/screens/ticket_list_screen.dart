import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart' as ui;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:reservation_chat_univercity_project/core/themes/app_colors.dart';
import 'package:reservation_chat_univercity_project/core/utils/navigator.dart';
import 'package:reservation_chat_univercity_project/core/widgets/format_reminder_date.dart';
import 'package:reservation_chat_univercity_project/core/widgets/global_error_section.dart';
import 'package:reservation_chat_univercity_project/core/widgets/global_loading_section.dart';
import 'package:reservation_chat_univercity_project/core/widgets/reminders_appbar_widget.dart';
import 'package:reservation_chat_univercity_project/features/support/bloc/support_bloc.dart';
import 'package:reservation_chat_univercity_project/features/support/models/support_ticket_model.dart';
import 'package:reservation_chat_univercity_project/features/support/screens/create_ticket_screen.dart';
import 'package:reservation_chat_univercity_project/features/support/screens/ticket_detail_screen.dart';

class TicketListScreen extends StatefulWidget {
  const TicketListScreen({super.key});

  @override
  State<TicketListScreen> createState() => _TicketListScreenState();
}

class _TicketListScreenState extends State<TicketListScreen>
    with WidgetsBindingObserver {
  String? _selectedStatus; // null means 'all'
  Timer? _pollingTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    context
        .read<SupportBloc>()
        .add(LoadTicketsEvent(statusFilter: _selectedStatus));
    _startPolling();
  }

  void _startPolling() {
    _pollingTimer?.cancel();
    // Poll ticket list every 20 seconds while visible
    _pollingTimer = Timer.periodic(const Duration(seconds: 20), (_) {
      if (mounted) {
        context
            .read<SupportBloc>()
            .add(RefreshTicketsEvent(statusFilter: _selectedStatus));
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
    super.dispose();
  }

  void _onFilterChanged(String? status) {
    setState(() => _selectedStatus = status);
    context
        .read<SupportBloc>()
        .add(LoadTicketsEvent(statusFilter: _selectedStatus));
  }

  @override
  Widget build(BuildContext context) {
    final bool isRTL = Directionality.of(context) == ui.TextDirection.rtl;
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary400,
        foregroundColor: Colors.white,
        elevation: 3,
        onPressed: () {
          goScreen(context: context, screen: const CreateTicketScreen());
        },
        child: const Icon(Icons.add_rounded, size: 28),
      ),
      body: SafeArea(
        child: Column(
          children: [
            RemindersAppbarWidget(
              title: 'ticket.my_tickets'.tr(),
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
              trailingIcon: GestureDetector(
                onTap: () {
                  goScreen(
                      context: context, screen: const CreateTicketScreen());
                },
                child: Container(
                  width: 36.r,
                  height: 36.r,
                  decoration: BoxDecoration(
                    color: AppColors.primary400.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.add_rounded,
                    color: AppColors.primary400,
                    size: 22.r,
                  ),
                ),
              ),
            ),

            // Status filter chips
            _buildFilterTabs(theme),

            SizedBox(height: 8.h),

            // Tickets list
            Expanded(
              child: BlocBuilder<SupportBloc, SupportState>(
                builder: (context, state) {
                  if (state is TicketsLoadingState) {
                    return Center(child: GlobalLoadingSection());
                  }

                  if (state is TicketsErrorState) {
                    return Center(
                      child: GlobalErrorSection(
                        message: state.message,
                        onRetry: () {
                          context.read<SupportBloc>().add(
                                LoadTicketsEvent(
                                    statusFilter: _selectedStatus),
                              );
                        },
                      ),
                    );
                  }

                  SupportTicketPage? page;
                  if (state is TicketsLoadedState) {
                    page = state.page;
                  }

                  if (page == null) {
                    return const SizedBox.shrink();
                  }

                  if (page.results.isEmpty) {
                    return _buildEmptyState(theme);
                  }

                  return RefreshIndicator(
                    onRefresh: () async {
                      context.read<SupportBloc>().add(
                            LoadTicketsEvent(statusFilter: _selectedStatus),
                          );
                    },
                    child: ListView.separated(
                      padding: EdgeInsets.symmetric(
                          horizontal: 20.w, vertical: 12.h),
                      itemCount: page.results.length,
                      separatorBuilder: (_, _) => SizedBox(height: 12.h),
                      itemBuilder: (context, index) {
                        final ticket = page!.results[index];
                        return _buildTicketCard(ticket, theme);
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterTabs(ThemeData theme) {
    final filters = [
      {'key': null, 'label': 'all'.tr()},
      {'key': 'open', 'label': 'ticket.status_open'.tr()},
      {'key': 'answered', 'label': 'ticket.status_answered'.tr()},
      {'key': 'closed', 'label': 'ticket.status_closed'.tr()},
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Row(
        children: filters.map((f) {
          final isSelected = _selectedStatus == f['key'];
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w),
            child: ChoiceChip(
              label: Text(
                f['label'] as String,
                style: TextStyle(
                  fontSize: 12.5.sp,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected
                      ? Colors.white
                      : theme.colorScheme.onSecondary,
                ),
              ),
              selected: isSelected,
              selectedColor: AppColors.primary400,
              backgroundColor: theme.colorScheme.shadow,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20.r),
              ),
              side: BorderSide.none,
              showCheckmark: false,
              onSelected: (_) => _onFilterChanged(f['key']),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTicketCard(SupportTicket ticket, ThemeData theme) {
    final dateInfo =
        formatReminderDateTime(ticket.updatedAt.toIso8601String());
    final dateStr = dateInfo['date'] ?? '';
    final timeStr = dateInfo['time'] ?? '';
    final formattedTime =
        timeStr.isNotEmpty ? '$dateStr  $timeStr' : dateStr;

    Color badgeBg;
    Color badgeFg;
    String badgeText;
    switch (ticket.status) {
      case 'answered':
        badgeBg = AppColors.primary400.withValues(alpha: 0.15);
        badgeFg = AppColors.primary400;
        badgeText = 'ticket.status_answered'.tr();
        break;
      case 'closed':
        badgeBg = Colors.grey.withValues(alpha: 0.2);
        badgeFg = Colors.grey.shade600;
        badgeText = 'ticket.status_closed'.tr();
        break;
      case 'open':
      default:
        badgeBg = Colors.amber.withValues(alpha: 0.15);
        badgeFg = Colors.amber.shade800;
        badgeText = 'ticket.status_open'.tr();
        break;
    }

    return GestureDetector(
      onTap: () async {
        await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => TicketDetailScreen(ticketId: ticket.id),
          ),
        );
        // Refresh when coming back
        if (mounted) {
          context
              .read<SupportBloc>()
              .add(LoadTicketsEvent(statusFilter: _selectedStatus));
        }
      },
      child: Container(
        padding: EdgeInsets.all(16.r),
        decoration: BoxDecoration(
          color: theme.colorScheme.shadow,
          borderRadius: BorderRadius.circular(20.r),
          border: ticket.unread
              ? Border.all(color: AppColors.primary400, width: 1.5)
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (ticket.unread) ...[
                  Container(
                    width: 8.r,
                    height: 8.r,
                    decoration: const BoxDecoration(
                      color: AppColors.primary400,
                      shape: BoxShape.circle,
                    ),
                  ),
                  SizedBox(width: 8.w),
                ],
                Expanded(
                  child: Text(
                    ticket.subject,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight:
                          ticket.unread ? FontWeight.w700 : FontWeight.w600,
                    ),
                  ),
                ),
                Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Text(
                    badgeText,
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: badgeFg,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 10.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${'ticket.last_updated'.tr()}: $formattedTime',
                  style: TextStyle(
                    fontSize: 11.sp,
                    color: theme.colorScheme.onSecondary,
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 14.r,
                  color: theme.colorScheme.onSecondary,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 72.r,
              height: 72.r,
              decoration: BoxDecoration(
                color: AppColors.primary400.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.support_agent_rounded,
                size: 38.r,
                color: AppColors.primary400,
              ),
            ),
            SizedBox(height: 16.h),
            Text(
              'ticket.empty_title'.tr(),
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              'ticket.empty_desc'.tr(),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.sp,
                color: theme.colorScheme.onSecondary,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
