part of 'profile_bloc.dart';

@immutable
sealed class ProfileState {
  const ProfileState();
}

final class ProfileInitial extends ProfileState {
  const ProfileInitial();
}

/// -------------------- Get Current User --------------------
class GetCurrentUserLoading extends ProfileState {
  const GetCurrentUserLoading();
}

class GetCurrentUserSuccess extends ProfileState {
  final UserModel user;

  const GetCurrentUserSuccess(this.user);
}

class GetCurrentUserError extends ProfileState {
  final String message;
  final AppErrorCode? errorCode;

  const GetCurrentUserError(this.message, {this.errorCode});
}

/// -------------------- Edit Profile --------------------
class EditProfileLoading extends ProfileState {
  const EditProfileLoading();
}

class EditProfileSuccess extends ProfileState {
  final UserModel user;

  const EditProfileSuccess(this.user);
}

class EditProfileError extends ProfileState {
  final String message;

  const EditProfileError(this.message);
}

/// -------------------- Notifications --------------------
class NotificationDataLoadingState extends ProfileState {
  const NotificationDataLoadingState();
}

class NotificationDataSuccessState extends ProfileState {
  final NotificationModel? notificationModel;

  const NotificationDataSuccessState(this.notificationModel);
}

class NotificationDataFailedState extends ProfileState {
  final String message;

  const NotificationDataFailedState(this.message);
}

class MarkNotificationAsReadSuccessState extends ProfileState {
  final NotificationDoc notification;

  const MarkNotificationAsReadSuccessState({required this.notification});
}

class MarkAllNotificationsAsReadSuccessState extends ProfileState {
  final int count;

  const MarkAllNotificationsAsReadSuccessState({required this.count});
}
