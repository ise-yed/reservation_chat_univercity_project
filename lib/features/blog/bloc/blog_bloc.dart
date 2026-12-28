import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:reservation_chat_univercity_project/core/utils/app_error.dart';
import 'package:reservation_chat_univercity_project/features/blog/service/blog_service.dart';
import 'package:reservation_chat_univercity_project/features/blog/service/model/blog_model.dart';

part 'blog_event.dart';
part 'blog_state.dart';

class BlogBloc extends Bloc<BlogEvent, BlogState> {
  final BlogServices blogServices;

  BlogBloc([BlogServices? blogServices])
    : blogServices = blogServices ?? BlogServices(),
      super(const BlogInitial()) {
    on<GetBlogHomeListEvent>(_onBlogHomeData);
  }

  Future<void> _onBlogHomeData(
    GetBlogHomeListEvent event,
    Emitter<BlogState> emit,
  ) async {
    if (event.page == 1 && !event.silent) {
      emit(const BlogHomeLoadingState());
    }

    try {
      final Future<List<String>>? tagsFuture = event.getTags
          ? blogServices.getTagsList().catchError((_) => const <String>[])
          : null;

      final dataList = await blogServices.getBlogHomeData(
        limit: event.limit,
        page: event.page,
        selectedTag: event.tag,
        search: event.search,
      );

      final List<String>? tags = tagsFuture != null ? await tagsFuture : null;

      emit(
        BlogHomeSuccessState(
          blogs: dataList,
          tagsList: tags,
          selectedTag: event.tag,
        ),
      );
    } catch (e) {
      emit(BlogHomeFailedState(message: getAppErrorMessage(e)));
    }
  }
}
