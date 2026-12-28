import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:reservation_chat_univercity_project/core/utils/navigator.dart';
import 'package:reservation_chat_univercity_project/core/utils/search_box_widget.dart';
import 'package:reservation_chat_univercity_project/core/widgets/global_error_section.dart';
import 'package:reservation_chat_univercity_project/core/widgets/global_loading_section.dart';
import 'package:reservation_chat_univercity_project/core/widgets/pagination_error.dart';
import 'package:reservation_chat_univercity_project/core/widgets/pagination_indicator.dart';
import 'package:reservation_chat_univercity_project/core/widgets/reminders_appbar_widget.dart';
import 'package:reservation_chat_univercity_project/features/appointments/screens/doctor_profile_booking_screen.dart';
import 'package:reservation_chat_univercity_project/features/home/bloc/home_bloc.dart';
import 'package:reservation_chat_univercity_project/features/home/services/model/home_models.dart';
import 'package:reservation_chat_univercity_project/features/home/widgets/home_shared_widgets.dart';
import 'package:reservation_chat_univercity_project/features/home/widgets/specialty_doctor_card.dart';

class SpecialtyDoctorsScreen extends StatefulWidget {
  final String? specialtyId;
  final String specialtyTitle;
  final HomeBloc? bloc;

  const SpecialtyDoctorsScreen({
    super.key,
    required this.specialtyId,
    required this.specialtyTitle,
    this.bloc,
  });

  @override
  State<SpecialtyDoctorsScreen> createState() => _SpecialtyDoctorsScreenState();
}

class _SpecialtyDoctorsScreenState extends State<SpecialtyDoctorsScreen> {
  static const int _pageSize = 10;

  final TextEditingController _searchController = TextEditingController();
  final PagingController<int, ProviderProfileModel> _pagingController =
      PagingController(firstPageKey: 1);
  Timer? _searchDebounce;

  late final HomeBloc _bloc;
  late final bool _ownsBloc;

  @override
  void initState() {
    super.initState();
    _ownsBloc = widget.bloc == null;
    _bloc = widget.bloc ?? HomeBloc();
    _pagingController.addPageRequestListener(_fetchPage);
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    _pagingController.dispose();
    if (_ownsBloc) {
      _bloc.close();
    }
    super.dispose();
  }

  void _fetchPage(int pageKey) {
    _bloc.add(
      GetSpecialtyDoctorsEvent(
        page: pageKey,
        pageSize: _pageSize,
        specialtyId: widget.specialtyId,
        search: _searchController.text.trim(),
      ),
    );
  }

  void _reloadFirstPage({bool silent = false}) {
    if (!silent) {
      _pagingController.value = const PagingState(
        nextPageKey: null,
        error: null,
        itemList: [],
      );
    }
    _bloc.add(
      GetSpecialtyDoctorsEvent(
        page: 1,
        pageSize: _pageSize,
        specialtyId: widget.specialtyId,
        search: _searchController.text.trim(),
        silent: silent,
      ),
    );
  }

  Future<void> _onRefresh() async {
    _reloadFirstPage(silent: true);
    await _bloc.stream
        .firstWhere(
          (state) =>
              state is SpecialtyDoctorsSuccessState ||
              state is SpecialtyDoctorsFailedState,
        )
        .timeout(const Duration(seconds: 12), onTimeout: () => _bloc.state);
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

    return BlocProvider<HomeBloc>.value(
      value: _bloc,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: SafeArea(
          child: BlocConsumer<HomeBloc, HomeState>(
            buildWhen: (_, current) =>
                current is SpecialtyDoctorsLoadingState ||
                current is SpecialtyDoctorsSuccessState ||
                current is SpecialtyDoctorsFailedState,
            listener: (context, state) {
              if (state is SpecialtyDoctorsSuccessState) {
                final dataModel = state.providersResponse;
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
              } else if (state is SpecialtyDoctorsFailedState) {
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
                    title: widget.specialtyTitle,
                    leadingIcon: const HomeAppBarBackButton(),
                  ),
                  SearchBoxWidget(
                    controller: _searchController,
                    backColor: cs.shadow,
                    haveFilter: false,
                    onChanged: _onSearchChanged,
                    onCloseTap: () {
                      _searchDebounce?.cancel();
                      _searchController.clear();
                      _reloadFirstPage();
                    },
                    margin: EdgeInsets.only(
                      left: 24.w,
                      right: 24.w,
                      top: 12.h,
                      bottom: 12.h,
                    ),
                  ),
                  if (state is SpecialtyDoctorsLoadingState && isFirstPageEmpty)
                    Expanded(child: GlobalLoadingSection())
                  else if (state is SpecialtyDoctorsFailedState &&
                      isFirstPageEmpty)
                    Expanded(
                      child: GlobalErrorSection(
                        message: state.message,
                        onRetry: _reloadFirstPage,
                      ),
                    )
                  else
                    Expanded(
                      child: RefreshIndicator(
                        backgroundColor: cs.primary,
                        color: Colors.white,
                        onRefresh: _onRefresh,
                        child: PagedListView<int, ProviderProfileModel>(
                          pagingController: _pagingController,
                          physics: const AlwaysScrollableScrollPhysics(
                            parent: BouncingScrollPhysics(),
                          ),
                          padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 24.h),
                          builderDelegate:
                              PagedChildBuilderDelegate<ProviderProfileModel>(
                                itemBuilder: (context, doctor, index) =>
                                    Padding(
                                      padding: EdgeInsets.only(bottom: 14.h),
                                      child: SpecialtyDoctorCard(
                                        doctor: doctor,
                                        onTap: () {
                                          goScreen(
                                            context: context,
                                            screen: DoctorProfileBookingScreen(
                                              providerId: doctor.id,
                                              initialDoctorName:
                                                  doctor.displayName,
                                              initialSpecialty:
                                                  doctor.specialtiesTitle,
                                            ),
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
                                      onRetry: _reloadFirstPage,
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
                                noItemsFoundIndicatorBuilder: (_) => Center(
                                  child: Padding(
                                    padding: EdgeInsets.all(24.r),
                                    child: Text(
                                      'doctors.no_doctors_found'.tr(),
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium,
                                    ),
                                  ),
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
      ),
    );
  }
}
