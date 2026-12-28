part of 'blog_bloc.dart';

@immutable
sealed class BlogEvent {}

class GetBlogHomeListEvent extends BlogEvent {
  final int page;
  final int limit;
  final String? tag;
  final bool getTags;
  final String? search;

  GetBlogHomeListEvent({
    required this.page,
    required this.limit,
    this.tag,
    this.getTags = false,
    this.search,
  });
}
