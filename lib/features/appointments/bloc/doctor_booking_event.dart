part of 'doctor_booking_bloc.dart';

@immutable
sealed class DoctorBookingEvent {
  const DoctorBookingEvent();
}

class LoadProviderAndOfferingsEvent extends DoctorBookingEvent {
  final String providerId;
  final String initialDate;

  const LoadProviderAndOfferingsEvent({
    required this.providerId,
    required this.initialDate,
  });
}

class SelectVisitModeOfferingEvent extends DoctorBookingEvent {
  final OfferingModel offering;
  final String date;

  const SelectVisitModeOfferingEvent({
    required this.offering,
    required this.date,
  });
}

class SelectBookingDateEvent extends DoctorBookingEvent {
  final String date;

  const SelectBookingDateEvent({required this.date});
}
