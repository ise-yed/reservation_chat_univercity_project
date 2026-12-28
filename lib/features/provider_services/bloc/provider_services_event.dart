part of 'provider_services_bloc.dart';

@immutable
sealed class ProviderServicesEvent {
  const ProviderServicesEvent();
}

class LoadProviderServicesEvent extends ProviderServicesEvent {
  final String? selectedProviderId;
  final bool silent;

  const LoadProviderServicesEvent({
    this.selectedProviderId,
    this.silent = false,
  });
}

class SelectProviderProfileEvent extends ProviderServicesEvent {
  final String providerId;

  const SelectProviderProfileEvent({required this.providerId});
}

class CreateOfferingEvent extends ProviderServicesEvent {
  final OfferingFormPayload payload;

  const CreateOfferingEvent({required this.payload});
}

class UpdateOfferingEvent extends ProviderServicesEvent {
  final String offeringId;
  final OfferingFormPayload payload;

  const UpdateOfferingEvent({required this.offeringId, required this.payload});
}

class ToggleOfferingStatusEvent extends ProviderServicesEvent {
  final ProviderOfferingModel offering;
  final bool isActive;

  const ToggleOfferingStatusEvent({
    required this.offering,
    required this.isActive,
  });
}

class CreateWorkingHourEvent extends ProviderServicesEvent {
  final int weekday;
  final String startTime;
  final String endTime;
  final bool isActive;

  const CreateWorkingHourEvent({
    required this.weekday,
    required this.startTime,
    required this.endTime,
    this.isActive = true,
  });
}

class UpdateWorkingHourEvent extends ProviderServicesEvent {
  final String workingHourId;
  final int weekday;
  final String startTime;
  final String endTime;
  final bool isActive;

  const UpdateWorkingHourEvent({
    required this.workingHourId,
    required this.weekday,
    required this.startTime,
    required this.endTime,
    required this.isActive,
  });
}

class ToggleWorkingHourStatusEvent extends ProviderServicesEvent {
  final WorkingHourModel workingHour;
  final bool isActive;

  const ToggleWorkingHourStatusEvent({
    required this.workingHour,
    required this.isActive,
  });
}

class CreateTimeOffEvent extends ProviderServicesEvent {
  final DateTime startAt;
  final DateTime endAt;
  final String reason;
  final bool isActive;

  const CreateTimeOffEvent({
    required this.startAt,
    required this.endAt,
    this.reason = '',
    this.isActive = true,
  });
}

class UpdateTimeOffEvent extends ProviderServicesEvent {
  final String timeOffId;
  final DateTime startAt;
  final DateTime endAt;
  final String reason;
  final bool isActive;

  const UpdateTimeOffEvent({
    required this.timeOffId,
    required this.startAt,
    required this.endAt,
    this.reason = '',
    required this.isActive,
  });
}

class ToggleTimeOffStatusEvent extends ProviderServicesEvent {
  final TimeOffModel timeOff;
  final bool isActive;

  const ToggleTimeOffStatusEvent({
    required this.timeOff,
    required this.isActive,
  });
}

class UpdateProviderScheduleSettingsEvent extends ProviderServicesEvent {
  final String title;
  final String bio;
  final int defaultSlotDurationMinutes;

  const UpdateProviderScheduleSettingsEvent({
    required this.title,
    required this.bio,
    required this.defaultSlotDurationMinutes,
  });
}
