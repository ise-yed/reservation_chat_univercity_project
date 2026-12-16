part of 'profile_bloc.dart';

@immutable
sealed class ProfileEvent {}

/// -------------------- Get Current User --------------------
class GetCurrentUserEvent extends ProfileEvent {
  GetCurrentUserEvent();
}

/// -------------------- Edit Profile --------------------
class EditProfileEvent extends ProfileEvent {
  final UserModel user;

  EditProfileEvent({required this.user});
}



// !Notification data
class NotificationDataEvent extends ProfileEvent {
  final int? page;
  final int? limit;
  final bool callSeen;

  NotificationDataEvent({this.page, this.limit, this.callSeen = false});
}

class MarkNotificationAsReadEvent extends ProfileEvent {
  final String id;

  MarkNotificationAsReadEvent({required this.id});
}

class MarkAllNotificationsAsReadEvent extends ProfileEvent {
  MarkAllNotificationsAsReadEvent();
}
