import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:reservation_chat_univercity_project/core/constants/app_setting.dart';
import 'package:reservation_chat_univercity_project/core/themes/app_colors.dart';
import 'package:reservation_chat_univercity_project/core/utils/navigator.dart';
import 'package:reservation_chat_univercity_project/core/utils/snakbar.dart';
import 'package:reservation_chat_univercity_project/core/widgets/global_error_section.dart';
import 'package:reservation_chat_univercity_project/core/widgets/global_loading_section.dart';
import 'package:reservation_chat_univercity_project/core/widgets/reminders_appbar_widget.dart';
import 'package:reservation_chat_univercity_project/features/appointments/bloc/appointments_bloc.dart';
import 'package:reservation_chat_univercity_project/features/appointments/screens/doctor_profile_booking_screen.dart';
import 'package:reservation_chat_univercity_project/features/appointments/screens/payment_gateway_screen.dart';
import 'package:reservation_chat_univercity_project/features/appointments/service/model/appointment_models.dart';
import 'package:reservation_chat_univercity_project/features/appointments/widgets/appointment_action_sheets.dart';
import 'package:reservation_chat_univercity_project/features/appointments/widgets/appointment_card.dart';
import 'package:reservation_chat_univercity_project/features/appointments/widgets/appointment_shared_widgets.dart';
import 'package:reservation_chat_univercity_project/features/appointments/widgets/appointment_status_tabs.dart';
import 'package:reservation_chat_univercity_project/features/messaging/screens/messaging_chat_screen.dart';
import 'package:reservation_chat_univercity_project/features/messaging/service/chat_service.dart';
import 'package:toastification/toastification.dart';

export 'package:reservation_chat_univercity_project/features/appointments/widgets/appointment_status_tabs.dart'
    show AppointmentFilterTab;

class AppointmentsScreen extends StatefulWidget {
  final AppointmentsBloc? bloc;

  const AppointmentsScreen({super.key, this.bloc});

  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen>
    with SingleTickerProviderStateMixin {
  AppointmentFilterTab _currentTab = AppointmentFilterTab.upcoming;
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;
  late final AppointmentsBloc _bloc;
  late final bool _ownsBloc;

  List<AppointmentModel> _appointments = const [];
  String? _loadingTargetId;

  bool get _isDoctorView => currentUserModel.role == 'provider';

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(
      begin: 0.3,
      end: 1.0,
    ).animate(_pulseController);

    _ownsBloc = widget.bloc == null;
    _bloc = widget.bloc ?? AppointmentsBloc();
    _bloc.add(FetchAppointmentsListEvent(isProviderRole: _isDoctorView));
  }

  @override
  void dispose() {
    _pulseController.dispose();
    if (_ownsBloc) {
      _bloc.close();
    }
    super.dispose();
  }

  Future<void> _onRefresh() async {
    _bloc.add(
      FetchAppointmentsListEvent(isProviderRole: _isDoctorView, silent: true),
    );
    await _bloc.stream
        .firstWhere(
          (state) =>
              state is AppointmentsListSuccessState ||
              state is AppointmentsListFailedState,
        )
        .timeout(const Duration(seconds: 12), onTimeout: () => _bloc.state);
  }

  List<AppointmentModel> _getFilteredAppointments(AppointmentFilterTab tab) {
    return _appointments.where((item) {
      switch (tab) {
        case AppointmentFilterTab.upcoming:
          return item.status == AppointmentStatusType.confirmed ||
              item.status == AppointmentStatusType.pending;
        case AppointmentFilterTab.completed:
          return item.status == AppointmentStatusType.completed;
        case AppointmentFilterTab.cancelled:
          return item.status == AppointmentStatusType.cancelledByCustomer ||
              item.status == AppointmentStatusType.cancelledByProvider ||
              item.status == AppointmentStatusType.noShow;
      }
    }).toList();
  }

  Future<void> _openAppointmentChat(
    BuildContext context,
    AppointmentModel item,
  ) async {
    String? conversationId = item.conversationId;

    if (conversationId == null || conversationId.isEmpty) {
      try {
        final access = await ChatServices().getAppointmentChatAccess(
          appointmentId: item.id,
        );
        conversationId = access.conversationId;
      } catch (_) {}
    }

    if (!context.mounted) return;

    if (conversationId == null || conversationId.isEmpty) {
      showCustomSnackBar(
        context: context,
        title: 'attention'.tr(),
        content: 'appointments.chat_not_ready'.tr(),
        status: ToastificationType.warning,
      );
      return;
    }

    await goScreen(
      context: context,
      screen: MessagingChatScreen(
        conversationId: conversationId,
        appointmentId: item.id,
        onBookNewAppointmentTap: _isDoctorView
            ? null
            : () {
                goScreen(
                  context: context,
                  screen: DoctorProfileBookingScreen(
                    providerId: item.provider.id,
                    initialDoctorName: item.provider.displayName,
                    initialSpecialty: item.provider.specialtiesTitle,
                  ),
                );
              },
      ),
    );

    if (mounted) {
      _bloc.add(
        FetchAppointmentsListEvent(isProviderRole: _isDoctorView, silent: true),
      );
    }
  }

  Future<void> _handleCancelTap(
    BuildContext context,
    AppointmentModel item,
  ) async {
    final counterpartName = _isDoctorView
        ? item.customer.fullName
        : item.provider.displayName;
    final reason = await showCancelAppointmentSheet(
      context: context,
      appointment: item,
      counterpartName: counterpartName,
    );
    if (reason == null || !mounted) return;

    _bloc.add(
      CancelAppointmentEvent(
        appointmentId: item.id,
        cancelReason: reason,
        isProviderRole: _isDoctorView,
      ),
    );
  }

  Future<void> _handleCompleteVisitTap(
    BuildContext context,
    AppointmentModel item,
  ) async {
    final counterpartName = _isDoctorView
        ? item.customer.fullName
        : item.provider.displayName;
    final confirmed = await showCompleteVisitConfirmationDialog(
      context: context,
      counterpartName: counterpartName,
    );
    if (!confirmed || !mounted) return;

    _bloc.add(CompleteOnlineVisitByDoctorEvent(appointmentId: item.id));
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AppointmentsBloc>.value(
      value: _bloc,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: SafeArea(
          child: Column(
            children: [
              RemindersAppbarWidget(
                title: _isDoctorView
                    ? 'appointments.doctor_title'.tr()
                    : 'appointments.my_appointments'.tr(),
                leadingIcon: Container(
                  width: 34.r,
                  height: 34.r,
                  decoration: BoxDecoration(
                    color: AppColors.primary50,
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.calendar_month_rounded,
                    size: 20.r,
                    color: AppColors.primary500,
                  ),
                ),
              ),
              Expanded(
                child: BlocConsumer<AppointmentsBloc, AppointmentsState>(
                  listener: (context, state) async {
                    if (state is AppointmentsListSuccessState) {
                      setState(() {
                        _appointments = state.appointments;
                        _loadingTargetId = null;
                      });
                    } else if (state is AppointmentActionLoadingState) {
                      setState(() => _loadingTargetId = state.targetId);
                    } else if (state is AppointmentActionSuccessState) {
                      setState(() => _loadingTargetId = null);
                      if (state.payUrl != null && state.payUrl!.isNotEmpty) {
                        final paid = await Navigator.of(context).push<bool>(
                          MaterialPageRoute(
                            builder: (_) => PaymentGatewayScreen(
                              payUrl: state.payUrl!,
                              paymentId: state.paymentId,
                            ),
                          ),
                        );
                        if (paid == true && context.mounted) {
                          _bloc.add(
                            FetchAppointmentsListEvent(
                              isProviderRole: _isDoctorView,
                              silent: true,
                            ),
                          );
                        }
                      } else {
                        showCustomSnackBar(
                          context: context,
                          title: 'success'.tr(),
                          content: state.message,
                          status: ToastificationType.success,
                        );
                      }
                    } else if (state is AppointmentActionFailedState) {
                      setState(() => _loadingTargetId = null);
                      showCustomSnackBar(
                        context: context,
                        title: 'error_title'.tr(),
                        content: state.message,
                        status: ToastificationType.error,
                      );
                    }
                  },
                  builder: (context, state) {
                    if (state is AppointmentsListLoadingState &&
                        _appointments.isEmpty) {
                      return GlobalLoadingSection();
                    }

                    if (state is AppointmentsListFailedState &&
                        _appointments.isEmpty) {
                      return GlobalErrorSection(
                        message: state.message,
                        onRetry: () {
                          _bloc.add(
                            FetchAppointmentsListEvent(
                              isProviderRole: _isDoctorView,
                            ),
                          );
                        },
                      );
                    }

                    final upcoming = _getFilteredAppointments(
                      AppointmentFilterTab.upcoming,
                    );
                    final completed = _getFilteredAppointments(
                      AppointmentFilterTab.completed,
                    );
                    final cancelled = _getFilteredAppointments(
                      AppointmentFilterTab.cancelled,
                    );
                    final filteredList = switch (_currentTab) {
                      AppointmentFilterTab.upcoming => upcoming,
                      AppointmentFilterTab.completed => completed,
                      AppointmentFilterTab.cancelled => cancelled,
                    };

                    return RefreshIndicator(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      color: Colors.white,
                      onRefresh: _onRefresh,
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(
                          parent: BouncingScrollPhysics(),
                        ),
                        padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 100.h),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            AppointmentStatusTabs(
                              currentTab: _currentTab,
                              upcomingCount: upcoming.length,
                              completedCount: completed.length,
                              cancelledCount: cancelled.length,
                              onTabChanged: (tab) {
                                setState(() => _currentTab = tab);
                              },
                            ),
                            SizedBox(height: 18.h),
                            if (filteredList.isEmpty)
                              const AppointmentEmptyStateCard()
                            else
                              ListView.separated(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: filteredList.length,
                                separatorBuilder: (_, __) =>
                                    SizedBox(height: 14.h),
                                itemBuilder: (context, index) {
                                  final item = filteredList[index];
                                  final bool isBusy =
                                      _loadingTargetId == item.id ||
                                      (item.payment != null &&
                                          _loadingTargetId == item.payment!.id);

                                  return AppointmentCard(
                                    appointment: item,
                                    isDoctorView: _isDoctorView,
                                    isBusy: isBusy,
                                    pulseAnimation: _pulseAnimation,
                                    onOpenChat: () =>
                                        _openAppointmentChat(context, item),
                                    onRetryOnlinePayment: () {
                                      if (item.payment == null) return;
                                      _bloc.add(
                                        RetryOnlinePaymentEvent(
                                          paymentId: item.payment!.id,
                                        ),
                                      );
                                    },
                                    onConfirmByDoctor: () {
                                      _bloc.add(
                                        ConfirmAppointmentByDoctorEvent(
                                          appointmentId: item.id,
                                        ),
                                      );
                                    },
                                    onCancelTap: () =>
                                        _handleCancelTap(context, item),
                                    onMarkInPersonPaid: () {
                                      if (item.payment == null) return;
                                      _bloc.add(
                                        MarkInPersonPaymentPaidEvent(
                                          paymentId: item.payment!.id,
                                        ),
                                      );
                                    },
                                    onCompleteVisitTap: () =>
                                        _handleCompleteVisitTap(context, item),
                                  );
                                },
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
