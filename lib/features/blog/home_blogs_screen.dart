import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:reservation_chat_univercity_project/core/themes/app_colors.dart';
import 'package:reservation_chat_univercity_project/core/utils/navigator.dart';
import 'package:reservation_chat_univercity_project/core/utils/search_box_widget.dart';
import 'package:reservation_chat_univercity_project/core/widgets/app_cached_image.dart';
import 'package:reservation_chat_univercity_project/core/widgets/global_error_section.dart';
import 'package:reservation_chat_univercity_project/core/widgets/global_loading_section.dart';
import 'package:reservation_chat_univercity_project/core/widgets/pagination_error.dart';
import 'package:reservation_chat_univercity_project/core/widgets/pagination_indicator.dart';
import 'package:reservation_chat_univercity_project/core/widgets/reminders_appbar_widget.dart';
import 'package:reservation_chat_univercity_project/features/appointments/service/model/appointment_models.dart';
import 'package:reservation_chat_univercity_project/features/blog/bloc/blog_bloc.dart';
import 'package:reservation_chat_univercity_project/features/blog/service/model/blog_model.dart';
import 'package:reservation_chat_univercity_project/features/blog/single_blog_screen.dart';
import 'package:reservation_chat_univercity_project/features/blog/widgets/blog_tags_filter.dart';
import 'package:shamsi_date/shamsi_date.dart';

class HomeBlogsScreen extends StatefulWidget {
  const HomeBlogsScreen({super.key});

  @override
  State<HomeBlogsScreen> createState() => _HomeBlogsScreenState();
}

class _HomeBlogsScreenState extends State<HomeBlogsScreen> {
  final PagingController<int, Blog> _pagingController = PagingController(
    firstPageKey: 1,
  );
  final TextEditingController _searchController = TextEditingController();
  Timer? _searchDebounce;

  String? _selectedTag;
  List<String> _tagsList = const [];
  bool _tagsLoaded = false;
  static const int _pageSize = 10;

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

  void _reloadFirstPage({bool refreshTags = false}) {
    if (refreshTags) {
      _tagsLoaded = false;
    }
    _pagingController.value = const PagingState(
      nextPageKey: null,
      error: null,
      itemList: [],
    );
    context.read<BlogBloc>().add(
      GetBlogHomeListEvent(
        page: 1,
        limit: _pageSize,
        tag: _selectedTag,
        getTags: refreshTags || !_tagsLoaded,
        search: _searchController.text.trim(),
      ),
    );
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      _reloadFirstPage();
    });
  }

  String _formatBlogDate(BuildContext context, String? isoString) {
    if (isoString == null || isoString.isEmpty) return '';
    final dt = DateTime.tryParse(isoString)?.toLocal();
    if (dt == null) return '';

    final bool isFa = context.locale.languageCode == 'fa';
    if (isFa) {
      final j = Jalali.fromDateTime(dt);
      final raw =
          '${j.year}/${j.month.toString().padLeft(2, '0')}/${j.day.toString().padLeft(2, '0')}';
      return toPersianDigits(raw);
    }
    return DateFormat('MMM d, yyyy', 'en').format(dt);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final bool isFa = context.locale.languageCode == 'fa';

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: BlocConsumer<BlogBloc, BlogState>(
          buildWhen: (previous, current) =>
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
                      onRefresh: () async {
                        _reloadFirstPage(refreshTags: true);
                      },
                      child: PagedListView<int, Blog>(
                        pagingController: _pagingController,
                        physics: const AlwaysScrollableScrollPhysics(
                          parent: BouncingScrollPhysics(),
                        ),
                        padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 110.h),
                        builderDelegate: PagedChildBuilderDelegate<Blog>(
                          itemBuilder: (context, item, index) => Padding(
                            padding: EdgeInsets.only(bottom: 12.h),
                            child: _BlogArticleCard(
                              blog: item,
                              dateText: _formatBlogDate(
                                context,
                                item.effectiveDateIso,
                              ),
                              readingTimeText: 'blog.reading_time'.tr(
                                namedArgs: {
                                  'minutes': isFa
                                      ? toPersianDigits(
                                          item.readingTimeMinutes.toString(),
                                        )
                                      : item.readingTimeMinutes.toString(),
                                },
                              ),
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
                          noItemsFoundIndicatorBuilder: (_) => Center(
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 28.w,
                                vertical: 48.h,
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    width: 68.r,
                                    height: 68.r,
                                    decoration: BoxDecoration(
                                      color: cs.surfaceContainerLow,
                                      shape: BoxShape.circle,
                                    ),
                                    alignment: Alignment.center,
                                    child: Icon(
                                      Icons.article_outlined,
                                      size: 32.r,
                                      color: cs.onSurfaceVariant,
                                    ),
                                  ),
                                  SizedBox(height: 14.h),
                                  Text(
                                    'blog.no_blogs_found'.tr(),
                                    style: textTheme.headlineMedium?.copyWith(
                                      fontSize: 15.5.sp,
                                      fontWeight: FontWeight.w700,
                                      color: cs.onSurface,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  SizedBox(height: 6.h),
                                  Text(
                                    'blog.no_blogs_desc'.tr(),
                                    style: textTheme.bodySmall?.copyWith(
                                      color: cs.onSurfaceVariant,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          ),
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

class _BlogArticleCard extends StatelessWidget {
  final Blog blog;
  final String dateText;
  final String readingTimeText;
  final VoidCallback onTap;

  const _BlogArticleCard({
    required this.blog,
    required this.dateText,
    required this.readingTimeText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final imageUrl = blog.resolvedImageUrl;

    return Material(
      color: cs.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(16.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16.r),
        child: Container(
          padding: EdgeInsets.all(14.r),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: cs.outline, width: 1),
            boxShadow: [
              BoxShadow(
                color: cs.shadow.withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (blog.tags.isNotEmpty) ...[
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8.w,
                          vertical: 2.h,
                        ),
                        decoration: BoxDecoration(
                          color: cs.primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(50.r),
                        ),
                        child: Text(
                          blog.tags.first,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleSmall?.copyWith(
                            color: cs.primary,
                            fontSize: 10.5.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      SizedBox(height: 6.h),
                    ],
                    Text(
                      blog.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium?.copyWith(
                        fontSize: 14.5.sp,
                        height: 1.45,
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface,
                      ),
                    ),
                    if (blog.summary.trim().isNotEmpty) ...[
                      SizedBox(height: 5.h),
                      Text(
                        blog.summary.trim(),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                          height: 1.5,
                        ),
                      ),
                    ],
                    SizedBox(height: 10.h),
                    Row(
                      children: [
                        if (dateText.isNotEmpty) ...[
                          Icon(
                            Icons.calendar_today_rounded,
                            size: 13.r,
                            color: cs.onSurfaceVariant,
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            dateText,
                            style: textTheme.titleSmall?.copyWith(
                              color: cs.onSurfaceVariant,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(width: 10.w),
                        ],
                        Icon(
                          Icons.schedule_rounded,
                          size: 13.r,
                          color: cs.onSurfaceVariant,
                        ),
                        SizedBox(width: 4.w),
                        Flexible(
                          child: Text(
                            readingTimeText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.titleSmall?.copyWith(
                              color: cs.onSurfaceVariant,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(width: 12.w),
              ClipRRect(
                borderRadius: BorderRadius.circular(12.r),
                child: SizedBox(
                  width: 96.w,
                  height: 96.w,
                  child: imageUrl != null
                      ? AppCachedImage(
                          url: imageUrl,
                          width: 96.w,
                          height: 96.w,
                          fit: BoxFit.cover,
                        )
                      : Container(
                          color: cs.surfaceContainerLow,
                          alignment: Alignment.center,
                          child: Icon(
                            Icons.article_outlined,
                            size: 30.r,
                            color: cs.primary.withValues(alpha: 0.65),
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
