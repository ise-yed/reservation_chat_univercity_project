part of 'appointments_bloc.dart';

@immutable
sealed class AppointmentsEvent {
  const AppointmentsEvent();
}

class FetchAppointmentsListEvent extends AppointmentsEvent {
  final bool isProviderRole;
  final bool silent;

  const FetchAppointmentsListEvent({
    required this.isProviderRole,
    this.silent = false,
  });
}

class CreateAppointmentBookingEvent extends AppointmentsEvent {
  final String providerId;
  final String offeringId;
  final String startAt;
  final String paymentMethod;
  final String notes;

  const CreateAppointmentBookingEvent({
    required this.providerId,
    required this.offeringId,
    required this.startAt,
    required this.paymentMethod,
    this.notes = '',
  });
}

class CancelAppointmentEvent extends AppointmentsEvent {
  final String appointmentId;
  final String cancelReason;
  final bool isProviderRole;

  const CancelAppointmentEvent({
    required this.appointmentId,
    required this.cancelReason,
    required this.isProviderRole,
  });
}

class ConfirmAppointmentByDoctorEvent extends AppointmentsEvent {
  final String appointmentId;

  const ConfirmAppointmentByDoctorEvent({required this.appointmentId});
}

class CompleteOnlineVisitByDoctorEvent extends AppointmentsEvent {
  final String appointmentId;

  const CompleteOnlineVisitByDoctorEvent({required this.appointmentId});
}

class MarkInPersonPaymentPaidEvent extends AppointmentsEvent {
  final String paymentId;

  const MarkInPersonPaymentPaidEvent({required this.paymentId});
}

class RetryOnlinePaymentEvent extends AppointmentsEvent {
  final String paymentId;

  const RetryOnlinePaymentEvent({required this.paymentId});
}
