part of 'profile_bloc.dart';

@immutable
abstract class ProfileState {}

class ProfileInitial extends ProfileState {}

/// -------------------- Get Current User --------------------
class GetCurrentUserLoading extends ProfileState {}

class GetCurrentUserSuccess extends ProfileState {
  final UserModel user;

  GetCurrentUserSuccess(this.user);
}

class GetCurrentUserError extends ProfileState {
  final String message;
  final AppErrorCode? errorCode;

  GetCurrentUserError(this.message, {this.errorCode});
}

/// -------------------- Edit Profile --------------------
class EditProfileLoading extends ProfileState {}

class EditProfileSuccess extends ProfileState {
  final UserModel user;

  EditProfileSuccess(this.user);
}

class EditProfileError extends ProfileState {
  final String message;

  EditProfileError(this.message);
}

// ! notification
class NotificationDataLoadingState extends ProfileState {}

class NotificationDataSuccessState extends ProfileState {
  final NotificationModel? notificationModel;

  NotificationDataSuccessState(this.notificationModel);
}

class NotificationDataFailedState extends ProfileState {
  final String message;

  NotificationDataFailedState(this.message);
}

class MarkNotificationAsReadSuccessState extends ProfileState {
  final NotificationDoc notification;

  MarkNotificationAsReadSuccessState({required this.notification});
}

class MarkAllNotificationsAsReadSuccessState extends ProfileState {
  final int count;

  MarkAllNotificationsAsReadSuccessState({required this.count});
}
