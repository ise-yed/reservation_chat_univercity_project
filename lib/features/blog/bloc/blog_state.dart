part of 'blog_bloc.dart';

@immutable
sealed class BlogState {
  const BlogState();
}

final class BlogInitial extends BlogState {
  const BlogInitial();
}

class BlogHomeLoadingState extends BlogState {
  const BlogHomeLoadingState();
}

class BlogHomeSuccessState extends BlogState {
  final BlogResponse blogs;
  final List<String>? tagsList;
  final String? selectedTag;

  const BlogHomeSuccessState({
    required this.blogs,
    this.tagsList,
    this.selectedTag,
  });
}

class BlogHomeFailedState extends BlogState {
  final String message;

  const BlogHomeFailedState({required this.message});
}
