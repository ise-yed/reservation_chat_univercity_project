import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:reservation_chat_univercity_project/core/constants/app_setting.dart';
import 'package:reservation_chat_univercity_project/core/utils/app_error.dart';
import 'package:reservation_chat_univercity_project/features/auth/service/models/user_model.dart';
import 'package:reservation_chat_univercity_project/features/profile/service/model/profile_models.dart';
import 'package:reservation_chat_univercity_project/features/profile/service/profile_service.dart';

part 'profile_event.dart';
part 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final ProfileService profileServices;

  ProfileBloc([ProfileService? services])
    : profileServices = services ?? ProfileService(),
      super(const ProfileInitial()) {
    on<GetCurrentUserEvent>(_onGetCurrentUser);
    on<EditProfileEvent>(_onEditProfile);
    on<NotificationDataEvent>(_onNotificationData);
    on<MarkNotificationAsReadEvent>(_onMarkNotificationAsRead);
    on<MarkAllNotificationsAsReadEvent>(_onMarkAllNotificationsAsRead);
  }

  Future<void> _onGetCurrentUser(
    GetCurrentUserEvent event,
    Emitter<ProfileState> emit,
  ) async {
    emit(const GetCurrentUserLoading());
    try {
      final user = await profileServices.getCurrentUser();
      currentUserModel = user;
      emit(GetCurrentUserSuccess(user));
    } on AppException catch (e) {
      emit(GetCurrentUserError(getAppErrorMessage(e), errorCode: e.code));
    } catch (e) {
      emit(GetCurrentUserError(getAppErrorMessage(e)));
    }
  }

  Future<void> _onEditProfile(
    EditProfileEvent event,
    Emitter<ProfileState> emit,
  ) async {
    emit(const EditProfileLoading());
    try {
      final user = await profileServices.editProfile(user: event.user);
      currentUserModel = user;
      emit(EditProfileSuccess(user));
    } catch (e) {
      emit(EditProfileError(getAppErrorMessage(e)));
    }
  }

  Future<void> _onNotificationData(
    NotificationDataEvent event,
    Emitter<ProfileState> emit,
  ) async {
    if (event.page == 1 && !event.silent) {
      emit(const NotificationDataLoadingState());
    }

    try {
      final dataList = await profileServices.getNotificationData(
        limit: event.limit,
        page: event.page,
      );
      if (event.callSeen) {
        await profileServices.seenNotification();
      }
      emit(NotificationDataSuccessState(dataList));
    } catch (e) {
      emit(NotificationDataFailedState(getAppErrorMessage(e)));
    }
  }

  Future<void> _onMarkNotificationAsRead(
    MarkNotificationAsReadEvent event,
    Emitter<ProfileState> emit,
  ) async {
    try {
      final updated = await profileServices.markNotificationAsRead(event.id);
      emit(MarkNotificationAsReadSuccessState(notification: updated));
    } catch (_) {
      // برای جلوگیری از به‌هم‌ریختگی UI لیست اعلان‌ها در خطای تک‌موردی
    }
  }

  Future<void> _onMarkAllNotificationsAsRead(
    MarkAllNotificationsAsReadEvent event,
    Emitter<ProfileState> emit,
  ) async {
    try {
      final count = await profileServices.markAllNotificationsAsRead();
      emit(MarkAllNotificationsAsReadSuccessState(count: count));
    } catch (e) {
      emit(NotificationDataFailedState(getAppErrorMessage(e)));
    }
  }
}
