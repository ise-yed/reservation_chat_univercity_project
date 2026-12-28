part of 'home_bloc.dart';

@immutable
sealed class HomeState {
  const HomeState();
}

final class HomeInitial extends HomeState {
  const HomeInitial();
}

class HomeDataLoadingState extends HomeState {
  const HomeDataLoadingState();
}

class HomeDataSuccessState extends HomeState {
  final List<CategoryModel> categories;
  final PaginatedProvidersResponse providersResponse;

  const HomeDataSuccessState({
    required this.categories,
    required this.providersResponse,
  });
}

class HomeDataFailedState extends HomeState {
  final String message;

  const HomeDataFailedState({required this.message});
}

class SpecialtyDoctorsLoadingState extends HomeState {
  const SpecialtyDoctorsLoadingState();
}

class SpecialtyDoctorsSuccessState extends HomeState {
  final PaginatedProvidersResponse providersResponse;

  const SpecialtyDoctorsSuccessState({required this.providersResponse});
}

class SpecialtyDoctorsFailedState extends HomeState {
  final String message;

  const SpecialtyDoctorsFailedState({required this.message});
}
