import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:reservation_chat_univercity_project/core/themes/app_colors.dart';
import 'package:reservation_chat_univercity_project/core/utils/navigator.dart';
import 'package:reservation_chat_univercity_project/core/widgets/global_error_section.dart';
import 'package:reservation_chat_univercity_project/core/widgets/global_loading_section.dart';
import 'package:reservation_chat_univercity_project/features/appointments/screens/doctor_profile_booking_screen.dart';
import 'package:reservation_chat_univercity_project/features/home/bloc/home_bloc.dart';
import 'package:reservation_chat_univercity_project/features/home/screens/specialty_doctors_screen.dart';
import 'package:reservation_chat_univercity_project/features/home/services/model/home_models.dart';
import 'package:reservation_chat_univercity_project/features/home/widgets/home_doctor_card.dart';
import 'package:reservation_chat_univercity_project/features/home/widgets/home_shared_widgets.dart';
import 'package:reservation_chat_univercity_project/features/home/widgets/home_specialties_section.dart';
import 'package:reservation_chat_univercity_project/features/home/widgets/home_top_header.dart';
import 'package:reservation_chat_univercity_project/features/home/widgets/home_urgent_banner.dart';

class HomeScreen extends StatefulWidget {
  final HomeBloc? bloc;

  const HomeScreen({super.key, this.bloc});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  static const int _homePreviewLimit = 2;

  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;
  late final HomeBloc _homeBloc;
  late final bool _ownsBloc;
  final Set<String> _bookmarkedIds = <String>{};

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(
      begin: 0.35,
      end: 1.0,
    ).animate(_pulseController);

    _ownsBloc = widget.bloc == null;
    _homeBloc = widget.bloc ?? HomeBloc();
    _homeBloc.add(const GetHomeDataEvent(pageSize: 10));
  }

  @override
  void dispose() {
    _pulseController.dispose();
    if (_ownsBloc) {
      _homeBloc.close();
    }
    super.dispose();
  }

  Future<void> _onRefresh() async {
    _homeBloc.add(const GetHomeDataEvent(pageSize: 10, silent: true));
    await _homeBloc.stream
        .firstWhere(
          (state) =>
              state is HomeDataSuccessState || state is HomeDataFailedState,
        )
        .timeout(const Duration(seconds: 12), onTimeout: () => _homeBloc.state);
  }

  void _openSpecialtyDoctors({
    required String? specialtyId,
    required String title,
  }) {
    goScreen(
      context: context,
      screen: SpecialtyDoctorsScreen(
        specialtyId: specialtyId,
        specialtyTitle: title,
      ),
    );
  }

  void _openDoctorBooking(ProviderProfileModel doctor) {
    goScreen(
      context: context,
      screen: DoctorProfileBookingScreen(
        providerId: doctor.id,
        initialDoctorName: doctor.displayName,
        initialSpecialty: doctor.specialtiesTitle,
      ),
    );
  }

  void _toggleBookmark(String doctorId) {
    setState(() {
      if (!_bookmarkedIds.remove(doctorId)) {
        _bookmarkedIds.add(doctorId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return BlocProvider<HomeBloc>.value(
      value: _homeBloc,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: Column(
          children: [
            const HomeTopHeader(),
            Expanded(
              child: BlocBuilder<HomeBloc, HomeState>(
                buildWhen: (_, current) =>
                    current is HomeDataLoadingState ||
                    current is HomeDataSuccessState ||
                    current is HomeDataFailedState,
                builder: (context, state) {
                  if (state is HomeDataLoadingState || state is HomeInitial) {
                    return GlobalLoadingSection();
                  }

                  if (state is HomeDataFailedState) {
                    return GlobalErrorSection(
                      message: state.message,
                      onRetry: () {
                        _homeBloc.add(const GetHomeDataEvent(pageSize: 10));
                      },
                    );
                  }

                  if (state is! HomeDataSuccessState) {
                    return const SizedBox.shrink();
                  }

                  final categories = state.categories;
                  final providers = state.providersResponse.results;
                  final previewCount = math.min(
                    providers.length,
                    _homePreviewLimit,
                  );

                  return RefreshIndicator(
                    backgroundColor: cs.primary,
                    color: Colors.white,
                    onRefresh: _onRefresh,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      padding: EdgeInsets.only(bottom: 96.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          HomeSpecialtiesSection(
                            categories: categories,
                            onSpecialtyTap: (category) => _openSpecialtyDoctors(
                              specialtyId: category.id,
                              title: category.name,
                            ),
                          ),
                          HomeUrgentConsultationBanner(
                            pulseAnimation: _pulseAnimation,
                          ),
                          Padding(
                            padding: EdgeInsets.fromLTRB(
                              16.w,
                              24.h,
                              16.w,
                              16.h,
                            ),
                            child: Column(
                              children: [
                                HomeSectionHeader(
                                  title: 'home.top_doctors_title'.tr(),
                                  fontSize: 16,
                                  trailing: InkWell(
                                    borderRadius: BorderRadius.circular(8.r),
                                    onTap: () => _openSpecialtyDoctors(
                                      specialtyId: null,
                                      title: 'home.all_doctors_title'.tr(),
                                    ),
                                    child: Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 4.w,
                                        vertical: 4.h,
                                      ),
                                      child: Row(
                                        children: [
                                          Text(
                                            'home.view_all'.tr(),
                                            style: textTheme.labelMedium
                                                ?.copyWith(
                                                  color: AppColors.primary500,
                                                ),
                                          ),
                                          SizedBox(width: 3.w),
                                          Icon(
                                            Icons.chevron_right_rounded,
                                            size: 18.r,
                                            color: AppColors.primary500,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(height: 12.h),
                                if (providers.isEmpty)
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      vertical: 36.h,
                                      horizontal: 16.w,
                                    ),
                                    decoration: BoxDecoration(
                                      color: cs.surfaceContainerLowest,
                                      borderRadius: BorderRadius.circular(16.r),
                                      border: Border.all(
                                        color: AppColors.text200Light,
                                      ),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      'home.no_active_doctors'.tr(),
                                      style: textTheme.bodyMedium?.copyWith(
                                        color: cs.onSurfaceVariant,
                                      ),
                                    ),
                                  )
                                else
                                  ListView.separated(
                                    shrinkWrap: true,
                                    padding: EdgeInsets.zero,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    itemCount: previewCount,
                                    separatorBuilder: (_, __) =>
                                        SizedBox(height: 14.h),
                                    itemBuilder: (context, index) {
                                      final provider = providers[index];
                                      return HomeDoctorCard(
                                        doctor: provider,
                                        isBookmarked: _bookmarkedIds.contains(
                                          provider.id,
                                        ),
                                        onBookmarkTap: () =>
                                            _toggleBookmark(provider.id),
                                        onBookTap: () =>
                                            _openDoctorBooking(provider),
                                      );
                                    },
                                  ),
                                SizedBox(height: 20.h),
                                const HomeSupportAssuranceCard(),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
