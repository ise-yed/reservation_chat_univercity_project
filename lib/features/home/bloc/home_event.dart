part of 'home_bloc.dart';

@immutable
sealed class HomeEvent {
  const HomeEvent();
}

class GetHomeDataEvent extends HomeEvent {
  final int pageSize;
  final bool silent;

  const GetHomeDataEvent({this.pageSize = 10, this.silent = false});
}

class GetSpecialtyDoctorsEvent extends HomeEvent {
  final int page;
  final int pageSize;
  final String? specialtyId;
  final String? search;
  final bool silent;

  const GetSpecialtyDoctorsEvent({
    required this.page,
    this.pageSize = 10,
    this.specialtyId,
    this.search,
    this.silent = false,
  });
}
