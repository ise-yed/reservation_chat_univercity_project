import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:reservation_chat_univercity_project/core/utils/snakbar.dart';
import 'package:reservation_chat_univercity_project/core/widgets/global_error_section.dart';
import 'package:reservation_chat_univercity_project/core/widgets/global_loading_section.dart';
import 'package:reservation_chat_univercity_project/core/widgets/pagination_error.dart';
import 'package:reservation_chat_univercity_project/core/widgets/pagination_indicator.dart';
import 'package:reservation_chat_univercity_project/core/widgets/reminders_appbar_widget.dart';
import 'package:reservation_chat_univercity_project/features/profile/bloc/profile_bloc.dart';
import 'package:reservation_chat_univercity_project/features/profile/service/model/profile_models.dart';
import 'package:reservation_chat_univercity_project/features/profile/widgets/notification_detail_sheet.dart';
import 'package:reservation_chat_univercity_project/features/profile/widgets/notification_item_widget.dart';
import 'package:reservation_chat_univercity_project/features/profile/widgets/profile_shared_widgets.dart';
import 'package:toastification/toastification.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  static const int _pageSize = 20;

  final PagingController<int, NotificationDoc> _pagingController =
      PagingController(firstPageKey: 1);

  @override
  void initState() {
    super.initState();
    _pagingController.addPageRequestListener(_fetchPage);
  }

  @override
  void dispose() {
    _pagingController.dispose();
    super.dispose();
  }

  void _fetchPage(int pageKey) {
    context.read<ProfileBloc>().add(
      NotificationDataEvent(page: pageKey, limit: _pageSize),
    );
  }

  Future<void> _onRefresh() async {
    final bloc = context.read<ProfileBloc>();
    bloc.add(
      const NotificationDataEvent(page: 1, limit: _pageSize, silent: true),
    );
    await bloc.stream
        .firstWhere(
          (state) =>
              state is NotificationDataSuccessState ||
              state is NotificationDataFailedState,
        )
        .timeout(const Duration(seconds: 12), onTimeout: () => bloc.state);
  }

  void _onNotificationTap(NotificationDoc item) {
    if (!item.isRead) {
      context.read<ProfileBloc>().add(MarkNotificationAsReadEvent(id: item.id));

      final currentList = _pagingController.itemList;
      if (currentList != null) {
        final updatedList = List<NotificationDoc>.from(currentList);
        final index = updatedList.indexWhere((e) => e.id == item.id);
        if (index != -1) {
          updatedList[index] = item.copyWith(
            isRead: true,
            readAt: DateTime.now(),
          );
          _pagingController.itemList = updatedList;
        }
      }
    }

    showNotificationDetailsSheet(
      context: context,
      notification: item.copyWith(isRead: true),
    );
  }

  void _markAllAsRead() {
    context.read<ProfileBloc>().add(const MarkAllNotificationsAsReadEvent());

    final currentList = _pagingController.itemList;
    if (currentList != null && currentList.isNotEmpty) {
      _pagingController.itemList = currentList
          .map((e) => e.copyWith(isRead: true))
          .toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: cs.surface,
      body: SafeArea(
        child: Column(
          children: [
            RemindersAppbarWidget(
              title: 'notifications'.tr(),
              leadingIcon: const ProfileAppBarBackButton(),
              trailingIcon: InkWell(
                borderRadius: BorderRadius.circular(50.r),
                onTap: _markAllAsRead,
                child: Tooltip(
                  message: 'mark_all_read'.tr(),
                  child: Container(
                    padding: EdgeInsets.all(6.r),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: cs.primary.withValues(alpha: 0.1),
                    ),
                    child: SvgPicture.asset(
                      'assets/icons/seen.svg',
                      width: 20.r,
                      height: 20.r,
                      colorFilter: ColorFilter.mode(
                        cs.primary,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(height: 10.h),
            BlocConsumer<ProfileBloc, ProfileState>(
              buildWhen: (_, current) =>
                  current is NotificationDataLoadingState ||
                  current is NotificationDataSuccessState ||
                  current is NotificationDataFailedState,
              listener: (context, state) {
                if (state is NotificationDataSuccessState) {
                  final dataModel = state.notificationModel;
                  if (dataModel == null) return;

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
                } else if (state is NotificationDataFailedState) {
                  _pagingController.error = state.message;
                } else if (state is MarkNotificationAsReadSuccessState) {
                  final currentList = _pagingController.itemList;
                  if (currentList != null) {
                    final updatedList = List<NotificationDoc>.from(currentList);
                    final index = updatedList.indexWhere(
                      (e) => e.id == state.notification.id,
                    );
                    if (index != -1) {
                      updatedList[index] = state.notification;
                      _pagingController.itemList = updatedList;
                    }
                  }
                } else if (state is MarkAllNotificationsAsReadSuccessState) {
                  final currentList = _pagingController.itemList;
                  if (currentList != null) {
                    _pagingController.itemList = currentList
                        .map((e) => e.copyWith(isRead: true))
                        .toList();
                  }
                  showCustomSnackBar(
                    context: context,
                    title: 'success'.tr(),
                    content: 'all_read_success'.tr(),
                    status: ToastificationType.success,
                  );
                }
              },
              builder: (context, state) {
                final isFirstPageEmpty =
                    _pagingController.itemList == null ||
                    _pagingController.itemList!.isEmpty;

                if (state is NotificationDataLoadingState && isFirstPageEmpty) {
                  return Expanded(child: GlobalLoadingSection());
                }

                if (state is NotificationDataFailedState && isFirstPageEmpty) {
                  return Expanded(
                    child: GlobalErrorSection(
                      message: state.message,
                      onRetry: _pagingController.refresh,
                    ),
                  );
                }

                return Expanded(
                  child: RefreshIndicator(
                    backgroundColor: cs.primary,
                    color: Colors.white,
                    onRefresh: _onRefresh,
                    child: PagedListView<int, NotificationDoc>(
                      pagingController: _pagingController,
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      padding: EdgeInsets.only(top: 8.h, bottom: 80.h),
                      builderDelegate:
                          PagedChildBuilderDelegate<NotificationDoc>(
                            itemBuilder: (context, item, index) =>
                                NotificationsItemWidget(
                                  isActive: true,
                                  notificationdata: item,
                                  onTap: () => _onNotificationTap(item),
                                ),
                            firstPageProgressIndicatorBuilder: (_) =>
                                GlobalLoadingSection(),
                            firstPageErrorIndicatorBuilder: (_) =>
                                GlobalErrorSection(
                                  message: _pagingController.error
                                      .toString()
                                      .replaceFirst('Exception: ', ''),
                                  onRetry:
                                      _pagingController.retryLastFailedRequest,
                                ),
                            noItemsFoundIndicatorBuilder: (_) =>
                                const NotificationEmptyState(),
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
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
