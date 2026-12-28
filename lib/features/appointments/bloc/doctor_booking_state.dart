part of 'doctor_booking_bloc.dart';

@immutable
sealed class DoctorBookingState {
  const DoctorBookingState();
}

final class DoctorBookingInitial extends DoctorBookingState {
  const DoctorBookingInitial();
}

class DoctorBookingLoadingState extends DoctorBookingState {
  const DoctorBookingLoadingState();
}

class DoctorBookingLoadedState extends DoctorBookingState {
  final ProviderProfileModel provider;
  final List<OfferingModel> offerings;
  final OfferingModel? selectedOffering;
  final String selectedDate;
  final bool isSlotsLoading;
  final List<AvailableSlotModel> slots;
  final String? slotsError;

  const DoctorBookingLoadedState({
    required this.provider,
    required this.offerings,
    required this.selectedOffering,
    required this.selectedDate,
    required this.isSlotsLoading,
    required this.slots,
    this.slotsError,
  });

  OfferingModel? get inPersonOffering {
    for (final offering in offerings) {
      if (offering.visitMode == VisitModeType.inPerson) return offering;
    }
    return null;
  }

  OfferingModel? get onlineChatOffering {
    for (final offering in offerings) {
      if (offering.visitMode == VisitModeType.onlineChat) return offering;
    }
    return null;
  }

  bool get hasBothVisitModes =>
      inPersonOffering != null && onlineChatOffering != null;

  DoctorBookingLoadedState copyWith({
    ProviderProfileModel? provider,
    List<OfferingModel>? offerings,
    OfferingModel? selectedOffering,
    String? selectedDate,
    bool? isSlotsLoading,
    List<AvailableSlotModel>? slots,
    String? slotsError,
    bool clearSlotsError = false,
  }) {
    return DoctorBookingLoadedState(
      provider: provider ?? this.provider,
      offerings: offerings ?? this.offerings,
      selectedOffering: selectedOffering ?? this.selectedOffering,
      selectedDate: selectedDate ?? this.selectedDate,
      isSlotsLoading: isSlotsLoading ?? this.isSlotsLoading,
      slots: slots ?? this.slots,
      slotsError: clearSlotsError ? null : (slotsError ?? this.slotsError),
    );
  }
}

class DoctorBookingFailedState extends DoctorBookingState {
  final String message;

  const DoctorBookingFailedState({required this.message});
}
