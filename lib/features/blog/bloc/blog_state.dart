part of 'blog_bloc.dart';

@immutable
sealed class BlogState {}

final class BlogInitial extends BlogState {}

class BlogHomeLoadingState extends BlogState {}

class BlogHomeSuccessState extends BlogState {
  final BlogResponse blogs;
  final List<String>? tagsList;
  final String? selectedTag;

  BlogHomeSuccessState({required this.blogs, this.tagsList, this.selectedTag});
}

class BlogHomeFailedState extends BlogState {
  final String message;

  BlogHomeFailedState({required this.message});
}
