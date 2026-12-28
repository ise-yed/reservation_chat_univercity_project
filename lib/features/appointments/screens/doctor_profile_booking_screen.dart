import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:reservation_chat_univercity_project/core/utils/snakbar.dart';
import 'package:reservation_chat_univercity_project/core/widgets/global_error_section.dart';
import 'package:reservation_chat_univercity_project/core/widgets/global_loading_section.dart';
import 'package:reservation_chat_univercity_project/core/widgets/reminders_appbar_widget.dart';
import 'package:reservation_chat_univercity_project/features/appointments/bloc/appointments_bloc.dart';
import 'package:reservation_chat_univercity_project/features/appointments/bloc/doctor_booking_bloc.dart';
import 'package:reservation_chat_univercity_project/features/appointments/screens/payment_gateway_screen.dart';
import 'package:reservation_chat_univercity_project/features/appointments/service/model/appointment_models.dart';
import 'package:reservation_chat_univercity_project/features/appointments/widgets/appointment_shared_widgets.dart';
import 'package:reservation_chat_univercity_project/features/appointments/widgets/booking_bottom_bar_and_sheet.dart';
import 'package:reservation_chat_univercity_project/features/appointments/widgets/booking_doctor_info_card.dart';
import 'package:reservation_chat_univercity_project/features/appointments/widgets/booking_schedule_section.dart';
import 'package:reservation_chat_univercity_project/features/appointments/widgets/booking_visit_mode_section.dart';
import 'package:reservation_chat_univercity_project/features/home/services/model/home_models.dart';
import 'package:toastification/toastification.dart';

class DoctorProfileBookingScreen extends StatefulWidget {
  final String? providerId;
  final String? initialDoctorName;
  final String? initialSpecialty;
  final String? initialAvatarUrl;
  final String? initialMedicalCode;

  const DoctorProfileBookingScreen({
    super.key,
    this.providerId,
    this.initialDoctorName,
    this.initialSpecialty,
    this.initialAvatarUrl,
    this.initialMedicalCode,
  });

  @override
  State<DoctorProfileBookingScreen> createState() =>
      _DoctorProfileBookingScreenState();
}

class _DoctorProfileBookingScreenState
    extends State<DoctorProfileBookingScreen> {
  int _selectedDateIndex = 0;
  String? _selectedSlotStartAt;
  PaymentMethodType _selectedInPersonPaymentMethod = PaymentMethodType.online;

  final TextEditingController _notesController = TextEditingController();

  late final List<BookingJalaliDay> _upcomingDays;
  late final DoctorBookingBloc _bookingBloc;
  late final AppointmentsBloc _submitBloc;

  @override
  void initState() {
    super.initState();
    _upcomingDays = BookingJalaliDay.generateUpcoming(7);
    _bookingBloc = DoctorBookingBloc();
    _submitBloc = AppointmentsBloc();

    if (widget.providerId != null && widget.providerId!.isNotEmpty) {
      _bookingBloc.add(
        LoadProviderAndOfferingsEvent(
          providerId: widget.providerId!,
          initialDate: _upcomingDays.first.gregorianDate,
        ),
      );
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    _bookingBloc.close();
    _submitBloc.close();
    super.dispose();
  }

  AvailableSlotModel? _findSelectedSlot(List<AvailableSlotModel> slots) {
    if (_selectedSlotStartAt == null) return null;
    for (final slot in slots) {
      if (slot.rawStartAt == _selectedSlotStartAt) return slot;
    }
    return null;
  }

  Future<void> _handleBookTap({
    required ProviderProfileModel provider,
    required OfferingModel offering,
    required BookingJalaliDay day,
    required AvailableSlotModel slot,
  }) async {
    final chosenMethod = await showBookingConfirmationSheet(
      context: context,
      provider: provider,
      offering: offering,
      day: day,
      slot: slot,
      initialPaymentMethod: _selectedInPersonPaymentMethod,
    );
    if (chosenMethod == null || !mounted) return;

    if (offering.visitMode == VisitModeType.inPerson) {
      _selectedInPersonPaymentMethod = chosenMethod;
    }

    _submitBloc.add(
      CreateAppointmentBookingEvent(
        providerId: provider.id,
        offeringId: offering.id,
        startAt: slot.rawStartAt,
        paymentMethod: chosenMethod.apiValue,
        notes: _notesController.text.trim(),
      ),
    );
  }

  Future<void> _handleBookingResult(
    BuildContext context,
    AppointmentsState state,
  ) async {
    if (state is CreateAppointmentFailedState) {
      showCustomSnackBar(
        context: context,
        title: 'error_title'.tr(),
        content: state.message,
        status: ToastificationType.error,
      );
      return;
    }

    if (state is! CreateAppointmentSuccessState) return;

    final appointment = state.appointment;
    if (appointment.payUrl != null && appointment.payUrl!.trim().isNotEmpty) {
      final paid = await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (_) => PaymentGatewayScreen(
            payUrl: appointment.payUrl!,
            paymentId: appointment.payment?.id,
            doctorName: appointment.provider.displayName,
            offeringTitle: appointment.offering.title,
            amountText: appointment.offering.priceFormatted,
          ),
        ),
      );

      if (!context.mounted) return;
      if (paid == true) {
        showCustomSnackBar(
          context: context,
          title: 'success'.tr(),
          content: 'booking.booking_success'.tr(),
          status: ToastificationType.success,
        );
        Navigator.of(context).maybePop(true);
      } else {
        final activeDay = _upcomingDays[_selectedDateIndex];
        _bookingBloc.add(SelectBookingDateEvent(date: activeDay.gregorianDate));
      }
      return;
    }

    showCustomSnackBar(
      context: context,
      title: 'success'.tr(),
      content: 'booking.booking_success'.tr(),
      status: ToastificationType.success,
    );
    Navigator.of(context).maybePop(true);
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<DoctorBookingBloc>.value(value: _bookingBloc),
        BlocProvider<AppointmentsBloc>.value(value: _submitBloc),
      ],
      child: BlocListener<AppointmentsBloc, AppointmentsState>(
        listenWhen: (previous, current) =>
            current is CreateAppointmentSuccessState ||
            current is CreateAppointmentFailedState,
        listener: _handleBookingResult,
        child: Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          body: SafeArea(
            child: Column(
              children: [
                RemindersAppbarWidget(
                  title: 'booking.screen_title'.tr(),
                  leadingIcon: const AppointmentAppBarBackButton(),
                ),
                Expanded(
                  child: BlocBuilder<DoctorBookingBloc, DoctorBookingState>(
                    builder: (context, state) {
                      if (state is DoctorBookingLoadingState ||
                          state is DoctorBookingInitial) {
                        return GlobalLoadingSection();
                      }

                      if (state is DoctorBookingFailedState) {
                        return GlobalErrorSection(
                          message: state.message,
                          onRetry: () {
                            if (widget.providerId != null) {
                              _bookingBloc.add(
                                LoadProviderAndOfferingsEvent(
                                  providerId: widget.providerId!,
                                  initialDate: _upcomingDays[_selectedDateIndex]
                                      .gregorianDate,
                                ),
                              );
                            }
                          },
                        );
                      }

                      if (state is! DoctorBookingLoadedState) {
                        return const SizedBox.shrink();
                      }

                      final activeDay = _upcomingDays[_selectedDateIndex];
                      final selectedSlot = _findSelectedSlot(state.slots);

                      return Stack(
                        children: [
                          SingleChildScrollView(
                            physics: const BouncingScrollPhysics(),
                            padding: EdgeInsets.fromLTRB(
                              16.w,
                              12.h,
                              16.w,
                              150.h,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                BookingDoctorInfoCard(
                                  provider: state.provider,
                                  fallbackDoctorName: widget.initialDoctorName,
                                  fallbackSpecialty: widget.initialSpecialty,
                                ),
                                SizedBox(height: 20.h),
                                if (state.offerings.isEmpty)
                                  const BookingNoOfferingsBox()
                                else ...[
                                  BookingVisitModeSection(
                                    offerings: state.offerings,
                                    selectedOffering: state.selectedOffering,
                                    onSelectOffering: (offering) {
                                      setState(
                                        () => _selectedSlotStartAt = null,
                                      );
                                      _bookingBloc.add(
                                        SelectVisitModeOfferingEvent(
                                          offering: offering,
                                          date: activeDay.gregorianDate,
                                        ),
                                      );
                                    },
                                  ),
                                  SizedBox(height: 16.h),
                                  if (state.selectedOffering != null) ...[
                                    BookingVisitModeContextBox(
                                      provider: state.provider,
                                      offering: state.selectedOffering!,
                                    ),
                                    SizedBox(height: 20.h),
                                    BookingCalendarSection(
                                      days: _upcomingDays,
                                      selectedDateIndex: _selectedDateIndex,
                                      onSelectDateIndex: (index) {
                                        setState(() {
                                          _selectedDateIndex = index;
                                          _selectedSlotStartAt = null;
                                        });
                                        _bookingBloc.add(
                                          SelectBookingDateEvent(
                                            date: _upcomingDays[index]
                                                .gregorianDate,
                                          ),
                                        );
                                      },
                                    ),
                                    SizedBox(height: 20.h),
                                    BookingTimeSlotsSection(
                                      activeDay: activeDay,
                                      isLoading: state.isSlotsLoading,
                                      errorMessage: state.slotsError,
                                      slots: state.slots,
                                      selectedSlotStartAt: _selectedSlotStartAt,
                                      onSelectSlot: (slot) {
                                        setState(() {
                                          _selectedSlotStartAt =
                                              slot.rawStartAt;
                                        });
                                      },
                                      onRetry: () {
                                        _bookingBloc.add(
                                          SelectBookingDateEvent(
                                            date: activeDay.gregorianDate,
                                          ),
                                        );
                                      },
                                    ),
                                    SizedBox(height: 20.h),
                                    BookingPatientNotesField(
                                      controller: _notesController,
                                    ),
                                    SizedBox(height: 16.h),
                                  ],
                                ],
                              ],
                            ),
                          ),
                          if (state.selectedOffering != null)
                            Positioned(
                              left: 0,
                              right: 0,
                              bottom: 0,
                              child: BookingStickyBottomBar(
                                offering: state.selectedOffering!,
                                selectedDay: activeDay,
                                selectedSlot: selectedSlot,
                                onBookTap: () {
                                  if (selectedSlot == null) return;
                                  _handleBookTap(
                                    provider: state.provider,
                                    offering: state.selectedOffering!,
                                    day: activeDay,
                                    slot: selectedSlot,
                                  );
                                },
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
        ),
      ),
    );
  }
}
