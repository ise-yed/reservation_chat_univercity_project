part of 'appointments_bloc.dart';

@immutable
sealed class AppointmentsState {
  const AppointmentsState();
}

final class AppointmentsInitial extends AppointmentsState {
  const AppointmentsInitial();
}

// --- لیست نوبت‌ها ---
class AppointmentsListLoadingState extends AppointmentsState {
  const AppointmentsListLoadingState();
}

class AppointmentsListSuccessState extends AppointmentsState {
  final List<AppointmentModel> appointments;
  final String? activeProviderId;

  const AppointmentsListSuccessState({
    required this.appointments,
    this.activeProviderId,
  });
}

class AppointmentsListFailedState extends AppointmentsState {
  final String message;

  const AppointmentsListFailedState({required this.message});
}

// --- ثبت نوبت جدید ---
class CreateAppointmentLoadingState extends AppointmentsState {
  const CreateAppointmentLoadingState();
}

class CreateAppointmentSuccessState extends AppointmentsState {
  final AppointmentModel appointment;

  const CreateAppointmentSuccessState({required this.appointment});
}

class CreateAppointmentFailedState extends AppointmentsState {
  final String message;

  const CreateAppointmentFailedState({required this.message});
}

// --- عملیات روی کارت نوبت (لغو، تایید، تکمیل، پرداخت) ---
class AppointmentActionLoadingState extends AppointmentsState {
  final String targetId;

  const AppointmentActionLoadingState({required this.targetId});
}

class AppointmentActionSuccessState extends AppointmentsState {
  final String message;
  final String? payUrl;
  final String? paymentId;

  const AppointmentActionSuccessState({
    required this.message,
    this.payUrl,
    this.paymentId,
  });
}

class AppointmentActionFailedState extends AppointmentsState {
  final String message;

  const AppointmentActionFailedState({required this.message});
}
