import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:reservation_chat_univercity_project/core/themes/app_colors.dart';
import 'package:reservation_chat_univercity_project/core/utils/navigator.dart';
import 'package:reservation_chat_univercity_project/core/utils/search_box_widget.dart';
import 'package:reservation_chat_univercity_project/core/widgets/global_error_section.dart';
import 'package:reservation_chat_univercity_project/core/widgets/global_loading_section.dart';
import 'package:reservation_chat_univercity_project/core/widgets/pagination_error.dart';
import 'package:reservation_chat_univercity_project/core/widgets/pagination_indicator.dart';
import 'package:reservation_chat_univercity_project/core/widgets/reminders_appbar_widget.dart';
import 'package:reservation_chat_univercity_project/features/blog/bloc/blog_bloc.dart';
import 'package:reservation_chat_univercity_project/features/blog/screens/single_blog_screen.dart';
import 'package:reservation_chat_univercity_project/features/blog/service/model/blog_model.dart';
import 'package:reservation_chat_univercity_project/features/blog/widgets/blog_article_card.dart';
import 'package:reservation_chat_univercity_project/features/blog/widgets/blog_shared_widgets.dart';
import 'package:reservation_chat_univercity_project/features/blog/widgets/blog_tags_filter.dart';

class HomeBlogsScreen extends StatefulWidget {
  const HomeBlogsScreen({super.key});

  @override
  State<HomeBlogsScreen> createState() => _HomeBlogsScreenState();
}

class _HomeBlogsScreenState extends State<HomeBlogsScreen> {
  static const int _pageSize = 10;

  final PagingController<int, Blog> _pagingController = PagingController(
    firstPageKey: 1,
  );
  final TextEditingController _searchController = TextEditingController();
  Timer? _searchDebounce;

  String? _selectedTag;
  List<String> _tagsList = const [];
  bool _tagsLoaded = false;

  @override
  void initState() {
    super.initState();
    _pagingController.addPageRequestListener(_fetchPage);
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    _pagingController.dispose();
    super.dispose();
  }

  void _fetchPage(int pageKey) {
    context.read<BlogBloc>().add(
      GetBlogHomeListEvent(
        page: pageKey,
        limit: _pageSize,
        tag: _selectedTag,
        getTags: pageKey == 1 && !_tagsLoaded,
        search: _searchController.text.trim(),
      ),
    );
  }

  void _reloadFirstPage({bool refreshTags = false, bool silent = false}) {
    if (refreshTags) {
      _tagsLoaded = false;
    }
    if (!silent) {
      _pagingController.value = const PagingState(
        nextPageKey: null,
        error: null,
        itemList: [],
      );
    }
    context.read<BlogBloc>().add(
      GetBlogHomeListEvent(
        page: 1,
        limit: _pageSize,
        tag: _selectedTag,
        getTags: refreshTags || !_tagsLoaded,
        search: _searchController.text.trim(),
        silent: silent,
      ),
    );
  }

  Future<void> _onRefresh() async {
    final bloc = context.read<BlogBloc>();
    _reloadFirstPage(refreshTags: true, silent: true);
    await bloc.stream
        .firstWhere(
          (state) =>
              state is BlogHomeSuccessState || state is BlogHomeFailedState,
        )
        .timeout(const Duration(seconds: 12), onTimeout: () => bloc.state);
  }

  void _onSearchChanged(String _) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      _reloadFirstPage();
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: BlocConsumer<BlogBloc, BlogState>(
          buildWhen: (_, current) =>
              current is BlogHomeLoadingState ||
              current is BlogHomeSuccessState ||
              current is BlogHomeFailedState,
          listener: (context, state) {
            if (state is BlogHomeSuccessState) {
              _selectedTag = state.selectedTag;
              if (state.tagsList != null) {
                setState(() {
                  _tagsList = state.tagsList!;
                  _tagsLoaded = true;
                });
              }

              final dataModel = state.blogs;
              final newItems = dataModel.results;
              final nextPageKey = dataModel.nextPage;

              if (dataModel.page == 1) {
                _pagingController.value = PagingState(
                  nextPageKey: nextPageKey,
                  error: null,
                  itemList: const [],
                );
              }

              if (nextPageKey == null) {
                _pagingController.appendLastPage(newItems);
              } else {
                _pagingController.appendPage(newItems, nextPageKey);
              }
            } else if (state is BlogHomeFailedState) {
              _pagingController.error = state.message;
            }
          },
          builder: (context, state) {
            final isFirstPageEmpty =
                _pagingController.itemList == null ||
                _pagingController.itemList!.isEmpty;

            return Column(
              children: [
                RemindersAppbarWidget(
                  title: 'blog.title',
                  leadingIcon: Container(
                    width: 34.r,
                    height: 34.r,
                    decoration: BoxDecoration(
                      color: AppColors.primary50,
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      Icons.article_rounded,
                      size: 20.r,
                      color: AppColors.primary500,
                    ),
                  ),
                ),
                SearchBoxWidget(
                  controller: _searchController,
                  haveFilter: false,
                  backColor: cs.shadow,
                  onChanged: _onSearchChanged,
                  onCloseTap: () {
                    _searchDebounce?.cancel();
                    _searchController.clear();
                    _reloadFirstPage();
                  },
                  margin: EdgeInsets.fromLTRB(20.w, 6.h, 20.w, 14.h),
                ),
                if (_tagsList.isNotEmpty) ...[
                  BlogTagsFilter(
                    tags: _tagsList,
                    selectedTag: _selectedTag,
                    onTagSelected: (tag) {
                      if (_selectedTag == tag) return;
                      setState(() => _selectedTag = tag);
                      _reloadFirstPage();
                    },
                  ),
                  SizedBox(height: 12.h),
                ],
                if (state is BlogHomeLoadingState && isFirstPageEmpty)
                  Expanded(child: GlobalLoadingSection())
                else if (state is BlogHomeFailedState && isFirstPageEmpty)
                  Expanded(
                    child: GlobalErrorSection(
                      message: state.message,
                      onRetry: () =>
                          _reloadFirstPage(refreshTags: !_tagsLoaded),
                    ),
                  )
                else
                  Expanded(
                    child: RefreshIndicator(
                      backgroundColor: cs.primary,
                      color: Colors.white,
                      onRefresh: _onRefresh,
                      child: PagedListView<int, Blog>(
                        pagingController: _pagingController,
                        physics: const AlwaysScrollableScrollPhysics(
                          parent: BouncingScrollPhysics(),
                        ),
                        padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 110.h),
                        builderDelegate: PagedChildBuilderDelegate<Blog>(
                          itemBuilder: (context, item, index) => Padding(
                            padding: EdgeInsets.only(bottom: 12.h),
                            child: BlogArticleCard(
                              blog: item,
                              onTap: () {
                                goScreen(
                                  context: context,
                                  screen: SingleBlogScreen(singleBlog: item),
                                );
                              },
                            ),
                          ),
                          firstPageProgressIndicatorBuilder: (_) =>
                              GlobalLoadingSection(),
                          firstPageErrorIndicatorBuilder: (_) =>
                              GlobalErrorSection(
                                message: _pagingController.error
                                    .toString()
                                    .replaceFirst('Exception: ', ''),
                                onRetry: () =>
                                    _reloadFirstPage(refreshTags: !_tagsLoaded),
                              ),
                          noItemsFoundIndicatorBuilder: (_) =>
                              const BlogEmptyState(),
                          newPageProgressIndicatorBuilder: (_) =>
                              GlobalPaginationLoadingSection(),
                          newPageErrorIndicatorBuilder: (_) =>
                              GlobalPaginationErrorSection(
                                message: _pagingController.error
                                    .toString()
                                    .replaceFirst('Exception: ', ''),
                                onRetry: () {
                                  final failedPageKey =
                                      _pagingController.nextPageKey ?? 1;
                                  _fetchPage(failedPageKey);
                                },
                              ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
