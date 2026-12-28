part of 'profile_bloc.dart';

@immutable
sealed class ProfileEvent {
  const ProfileEvent();
}

/// -------------------- Get Current User --------------------
class GetCurrentUserEvent extends ProfileEvent {
  const GetCurrentUserEvent();
}

/// -------------------- Edit Profile --------------------
class EditProfileEvent extends ProfileEvent {
  final UserModel user;

  const EditProfileEvent({required this.user});
}

/// -------------------- Notifications --------------------
class NotificationDataEvent extends ProfileEvent {
  final int? page;
  final int? limit;
  final bool callSeen;
  final bool silent;

  const NotificationDataEvent({
    this.page,
    this.limit,
    this.callSeen = false,
    this.silent = false,
  });
}

class MarkNotificationAsReadEvent extends ProfileEvent {
  final String id;

  const MarkNotificationAsReadEvent({required this.id});
}

class MarkAllNotificationsAsReadEvent extends ProfileEvent {
  const MarkAllNotificationsAsReadEvent();
}
