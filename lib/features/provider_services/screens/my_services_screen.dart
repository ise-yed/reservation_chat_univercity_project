import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:reservation_chat_univercity_project/core/themes/app_colors.dart';
import 'package:reservation_chat_univercity_project/core/utils/snakbar.dart';
import 'package:reservation_chat_univercity_project/core/widgets/global_error_section.dart';
import 'package:reservation_chat_univercity_project/core/widgets/global_loading_section.dart';
import 'package:reservation_chat_univercity_project/core/widgets/reminders_appbar_widget.dart';
import 'package:reservation_chat_univercity_project/features/appointments/service/model/appointment_models.dart';
import 'package:reservation_chat_univercity_project/features/provider_services/bloc/provider_services_bloc.dart';
import 'package:reservation_chat_univercity_project/features/provider_services/service/model/provider_services_models.dart';
import 'package:reservation_chat_univercity_project/features/provider_services/widgets/offering_card.dart';
import 'package:reservation_chat_univercity_project/features/provider_services/widgets/offering_form_sheet.dart';
import 'package:reservation_chat_univercity_project/features/provider_services/widgets/provider_service_shared_widgets.dart';
import 'package:reservation_chat_univercity_project/features/provider_services/widgets/provider_settings_sheet.dart';
import 'package:reservation_chat_univercity_project/features/provider_services/widgets/time_off_card.dart';
import 'package:reservation_chat_univercity_project/features/provider_services/widgets/time_off_form_sheet.dart';
import 'package:reservation_chat_univercity_project/features/provider_services/widgets/working_hour_card.dart';
import 'package:reservation_chat_univercity_project/features/provider_services/widgets/working_hour_form_sheet.dart';
import 'package:toastification/toastification.dart';

class MyServicesScreen extends StatefulWidget {
  final ProviderServicesBloc? bloc;

  const MyServicesScreen({super.key, this.bloc});

  @override
  State<MyServicesScreen> createState() => _MyServicesScreenState();
}

class _MyServicesScreenState extends State<MyServicesScreen> {
  late final ProviderServicesBloc _bloc;
  late final bool _ownsBloc;
  int _selectedTabIndex = 0;
  bool _isSheetOpen = false;

  @override
  void initState() {
    super.initState();
    _ownsBloc = widget.bloc == null;
    _bloc = widget.bloc ?? ProviderServicesBloc();
    if (_bloc.state is ProviderServicesInitial) {
      _bloc.add(LoadProviderServicesEvent());
    }
  }

  @override
  void dispose() {
    if (_ownsBloc) {
      _bloc.close();
    }
    super.dispose();
  }

  Future<void> _onRefresh() async {
    _bloc.add(LoadProviderServicesEvent(silent: true));
    await _bloc.stream
        .firstWhere(
          (state) =>
              state is ProviderServicesLoaded ||
              state is ProviderServicesEmptyProfile ||
              state is ProviderServicesError ||
              state is ProviderServiceActionError,
        )
        .timeout(const Duration(seconds: 12), onTimeout: () => _bloc.state);
  }

  Future<void> _openSheet(Widget sheet) async {
    _isSheetOpen = true;
    try {
      await showProviderModalSheet<void>(
        context: context,
        builder: (_) => sheet,
      );
    } finally {
      _isSheetOpen = false;
    }
  }

  void _showSnackBar(String message, {required bool isError}) {
    if (!mounted) return;
    showCustomSnackBar(
      context: context,
      title: isError ? 'error_title'.tr() : 'info'.tr(),
      content: message,
      status: isError ? ToastificationType.error : ToastificationType.info,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _bloc,
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              RemindersAppbarWidget(
                title: 'nav.my_services'.tr(),
                leadingIcon: Container(
                  width: 38.r,
                  height: 38.r,
                  decoration: BoxDecoration(
                    color: AppColors.primary50,
                    borderRadius: BorderRadius.circular(11.r),
                  ),
                  child: Icon(
                    Icons.medical_services_rounded,
                    color: AppColors.primary500,
                    size: 20.r,
                  ),
                ),
              ),
              Expanded(
                child:
                    BlocConsumer<ProviderServicesBloc, ProviderServicesState>(
                      listener: (context, state) {
                        if (state is ProviderServiceActionSuccess) {
                          _showSnackBar(state.message, isError: false);
                        } else if (state is ProviderServiceActionError &&
                            !_isSheetOpen) {
                          _showSnackBar(state.message, isError: true);
                        }
                      },
                      builder: (context, state) {
                        if (state is ProviderServicesInitial ||
                            state is ProviderServicesLoading) {
                          return GlobalLoadingSection();
                        }

                        if (state is ProviderServicesError) {
                          return GlobalErrorSection(
                            message: state.message,
                            onRetry: () =>
                                _bloc.add(LoadProviderServicesEvent()),
                          );
                        }

                        if (state is ProviderServicesEmptyProfile) {
                          return _EmptyProviderProfileView(
                            onRetry: () =>
                                _bloc.add(LoadProviderServicesEvent()),
                          );
                        }

                        final data = state.dataOrNull;
                        if (data == null) {
                          return GlobalLoadingSection();
                        }

                        final busyTargetId =
                            state is ProviderServiceActionLoading
                            ? state.targetId
                            : null;

                        return RefreshIndicator(
                          backgroundColor: Theme.of(context)
                              .colorScheme
                              .primary,
                          color: AppColors.primary500,
                          onRefresh: _onRefresh,
                          child: SingleChildScrollView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: EdgeInsets.fromLTRB(
                              16.w,
                              16.h,
                              16.w,
                              100.h,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (data.profiles.length > 1) ...[
                                  ProviderProfileSwitcherBar(
                                    profiles: data.profiles,
                                    selectedProfileId: data.selectedProfile.id,
                                    onSelect: (id) => _bloc.add(
                                      SelectProviderProfileEvent(
                                        providerId: id,
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: 12.h),
                                ],
                                ProviderProfileHeaderCard(
                                  profile: data.selectedProfile,
                                  canManageOfferings: data.canManageOfferings,
                                  onEditSettings: () => _openSheet(
                                    ProviderSettingsSheet(
                                      bloc: _bloc,
                                      profile: data.selectedProfile,
                                    ),
                                  ),
                                ),
                                SizedBox(height: 14.h),
                                _SegmentedTabs(
                                  selectedIndex: _selectedTabIndex,
                                  offeringsCount: data.offerings.length,
                                  workingHoursCount: data.workingHours.length,
                                  timeOffsCount: data.timeOffs.length,
                                  onSelect: (index) {
                                    setState(() => _selectedTabIndex = index);
                                  },
                                ),
                                SizedBox(height: 16.h),
                                if (_selectedTabIndex == 0)
                                  _buildOfferingsSection(data, busyTargetId)
                                else if (_selectedTabIndex == 1)
                                  _buildWorkingHoursSection(data, busyTargetId)
                                else
                                  _buildTimeOffsSection(data, busyTargetId),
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
      ),
    );
  }

  Widget _buildOfferingsSection(
    ProviderServicesData data,
    String? busyTargetId,
  ) {
    final canManage = data.canManageOfferings;

    void openOfferingSheet([ProviderOfferingModel? existing]) {
      _openSheet(
        OfferingFormSheet(
          bloc: _bloc,
          categories: data.categories,
          defaultDurationMinutes:
              data.selectedProfile.defaultSlotDurationMinutes,
          existing: existing,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProviderSectionHeaderRow(
          title: 'provider_services.offerings_title'.tr(),
          count: data.offerings.length,
          actionLabel: canManage
              ? 'provider_services.new_offering_btn'.tr()
              : null,
          onAction: canManage ? () => openOfferingSheet() : null,
        ),
        if (!canManage) ...[
          SizedBox(height: 10.h),
          const _ReadOnlyOfferingsNotice(),
        ],
        SizedBox(height: 12.h),
        if (data.offerings.isEmpty)
          ProviderSectionEmptyState(
            icon: Icons.medical_services_outlined,
            title: 'provider_services.offerings_empty_title'.tr(),
            subtitle: canManage
                ? 'provider_services.offerings_empty_desc_manageable'.tr()
                : 'provider_services.offerings_empty_desc_readonly'.tr(),
            actionLabel: canManage
                ? 'provider_services.add_new_offering_btn'.tr()
                : null,
            onAction: canManage ? () => openOfferingSheet() : null,
          )
        else
          ...data.offerings.map(
            (item) => Padding(
              padding: EdgeInsets.only(bottom: 12.h),
              child: OfferingCard(
                offering: item,
                canManage: canManage,
                isBusy: busyTargetId == item.id,
                onToggleActive: (value) => _bloc.add(
                  ToggleOfferingStatusEvent(offering: item, isActive: value),
                ),
                onEdit: () => openOfferingSheet(item),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildWorkingHoursSection(
    ProviderServicesData data,
    String? busyTargetId,
  ) {
    void openWorkingHourSheet([WorkingHourModel? existing]) {
      _openSheet(
        WorkingHourFormSheet(
          bloc: _bloc,
          existingWorkingHours: data.workingHours,
          existing: existing,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProviderSectionHeaderRow(
          title: 'provider_services.working_hours_title'.tr(),
          count: data.workingHours.length,
          actionLabel: 'provider_services.new_working_hour_btn'.tr(),
          onAction: () => openWorkingHourSheet(),
        ),
        SizedBox(height: 12.h),
        WorkingWeekSummaryStrip(workingHours: data.workingHours),
        SizedBox(height: 12.h),
        if (data.workingHours.isEmpty)
          ProviderSectionEmptyState(
            icon: Icons.calendar_month_outlined,
            title: 'provider_services.working_hours_empty_title'.tr(),
            subtitle: 'provider_services.working_hours_empty_desc'.tr(),
            actionLabel: 'provider_services.add_working_hour_btn'.tr(),
            onAction: () => openWorkingHourSheet(),
          )
        else
          ...data.workingHours.map(
            (item) => Padding(
              padding: EdgeInsets.only(bottom: 10.h),
              child: WorkingHourCard(
                workingHour: item,
                isBusy: busyTargetId == item.id,
                onToggleActive: (value) => _bloc.add(
                  ToggleWorkingHourStatusEvent(
                    workingHour: item,
                    isActive: value,
                  ),
                ),
                onEdit: () => openWorkingHourSheet(item),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildTimeOffsSection(
    ProviderServicesData data,
    String? busyTargetId,
  ) {
    void openTimeOffSheet([TimeOffModel? existing]) {
      _openSheet(TimeOffFormSheet(bloc: _bloc, existing: existing));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProviderSectionHeaderRow(
          title: 'provider_services.time_offs_title'.tr(),
          count: data.timeOffs.length,
          actionLabel: 'provider_services.add_time_off_short_btn'.tr(),
          onAction: () => openTimeOffSheet(),
        ),
        SizedBox(height: 12.h),
        if (data.timeOffs.isEmpty)
          ProviderSectionEmptyState(
            icon: Icons.event_busy_outlined,
            title: 'provider_services.time_offs_empty_title'.tr(),
            subtitle: 'provider_services.time_offs_empty_desc'.tr(),
            actionLabel: 'provider_services.add_new_time_off_btn'.tr(),
            onAction: () => openTimeOffSheet(),
          )
        else
          ...data.timeOffs.map(
            (item) => Padding(
              padding: EdgeInsets.only(bottom: 10.h),
              child: TimeOffCard(
                timeOff: item,
                isBusy: busyTargetId == item.id,
                onToggleActive: (value) => _bloc.add(
                  ToggleTimeOffStatusEvent(timeOff: item, isActive: value),
                ),
                onEdit: () => openTimeOffSheet(item),
              ),
            ),
          ),
      ],
    );
  }
}

class _SegmentedTabs extends StatelessWidget {
  final int selectedIndex;
  final int offeringsCount;
  final int workingHoursCount;
  final int timeOffsCount;
  final ValueChanged<int> onSelect;

  const _SegmentedTabs({
    required this.selectedIndex,
    required this.offeringsCount,
    required this.workingHoursCount,
    required this.timeOffsCount,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final items = [
      ('provider_services.offerings_title'.tr(), offeringsCount),
      ('provider_services.tab_working_hours'.tr(), workingHoursCount),
      ('provider_services.tab_time_offs'.tr(), timeOffsCount),
    ];
    final cs = Theme.of(context).colorScheme;
    final bool isFa = context.locale.languageCode == 'fa';

    return Container(
      padding: EdgeInsets.all(4.r),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.text200Light),
      ),
      child: Row(
        children: List.generate(items.length, (index) {
          final selected = index == selectedIndex;
          final (label, count) = items[index];
          final countText = isFa
              ? toPersianDigits(count.toString())
              : count.toString();
          return Expanded(
            child: GestureDetector(
              onTap: () => onSelect(index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 4.w),
                decoration: BoxDecoration(
                  color: selected ? AppColors.primary500 : Colors.transparent,
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: selected ? Colors.white : cs.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                        fontSize: 11.sp,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      '($countText)',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: selected
                            ? Colors.white.withValues(alpha: 0.9)
                            : cs.onSurfaceVariant,
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _ReadOnlyOfferingsNotice extends StatelessWidget {
  const _ReadOnlyOfferingsNotice();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: AppColors.primary50,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.primary200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            size: 18.r,
            color: AppColors.primary500,
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              'provider_services.readonly_offerings_notice'.tr(),
              style: textTheme.bodySmall?.copyWith(
                color: AppColors.primary700,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyProviderProfileView extends StatelessWidget {
  final VoidCallback onRetry;

  const _EmptyProviderProfileView({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.r),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64.r,
              height: 64.r,
              decoration: const BoxDecoration(
                color: AppColors.primary50,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.badge_outlined,
                size: 32.r,
                color: AppColors.primary500,
              ),
            ),
            SizedBox(height: 14.h),
            Text(
              'provider_services.empty_profile_title'.tr(),
              textAlign: TextAlign.center,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              'provider_services.empty_profile_desc'.tr(),
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
            ),
            SizedBox(height: 16.h),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: Text('provider_services.recheck_btn'.tr()),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary500,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
