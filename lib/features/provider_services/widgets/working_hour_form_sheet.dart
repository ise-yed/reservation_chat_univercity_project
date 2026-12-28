import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:reservation_chat_univercity_project/core/themes/app_colors.dart';
import 'package:reservation_chat_univercity_project/features/provider_services/bloc/provider_services_bloc.dart';
import 'package:reservation_chat_univercity_project/features/provider_services/service/model/provider_services_models.dart';
import 'package:reservation_chat_univercity_project/features/provider_services/widgets/provider_service_shared_widgets.dart';

/// باتم‌شیت افزودن یا ویرایش شیفت ساعت کاری هفتگی
class WorkingHourFormSheet extends StatefulWidget {
  final ProviderServicesBloc bloc;
  final List<WorkingHourModel> existingWorkingHours;
  final WorkingHourModel? existing;

  const WorkingHourFormSheet({
    super.key,
    required this.bloc,
    required this.existingWorkingHours,
    this.existing,
  });

  @override
  State<WorkingHourFormSheet> createState() => _WorkingHourFormSheetState();
}

class _WorkingHourFormSheetState extends State<WorkingHourFormSheet> {
  late int _weekday;
  late TimeOfDay _startTime;
  late TimeOfDay _endTime;
  late bool _isActive;
  String? _errorMessage;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final item = widget.existing;
    _weekday = item?.weekday ?? 5; // پیش‌فرض شنبه
    _startTime = item?.startTimeOfDay ?? const TimeOfDay(hour: 9, minute: 0);
    _endTime = item?.endTimeOfDay ?? const TimeOfDay(hour: 13, minute: 0);
    _isActive = item?.isActive ?? true;
  }

  Future<void> _pickTime({required bool isStart}) async {
    final initial = isStart ? _startTime : _endTime;
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
      helpText: isStart
          ? 'provider_services.work_start_time_help'.tr()
          : 'provider_services.work_end_time_help'.tr(),
      cancelText: 'cancel'.tr(),
      confirmText: 'confirm'.tr(),
      builder: (dialogCtx, child) {
        return MediaQuery(
          data: MediaQuery.of(dialogCtx).copyWith(alwaysUse24HourFormat: true),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
    if (!mounted || picked == null) return;
    setState(() {
      _errorMessage = null;
      if (isStart) {
        _startTime = picked;
      } else {
        _endTime = picked;
      }
    });
  }

  void _submit() {
    final startMin = WorkingHourModel.timeOfDayToMinutes(_startTime);
    final endMin = WorkingHourModel.timeOfDayToMinutes(_endTime);

    if (endMin <= startMin) {
      setState(() {
        _errorMessage = 'provider_services.end_after_start_time_error'.tr();
      });
      return;
    }

    if (_isActive) {
      final hasOverlap = widget.existingWorkingHours.any(
        (item) => item.overlapsWith(
          candidateWeekday: _weekday,
          candidateStartMinutes: startMin,
          candidateEndMinutes: endMin,
          excludingId: widget.existing?.id,
        ),
      );
      if (hasOverlap) {
        setState(() {
          _errorMessage = 'provider_services.working_hour_overlap_error'.tr(
            namedArgs: {'day': PersianWeekdays.nameOf(_weekday)},
          );
        });
        return;
      }
    }

    setState(() => _errorMessage = null);

    final startStr = WorkingHourModel.formatTimeOfDayApi(_startTime);
    final endStr = WorkingHourModel.formatTimeOfDayApi(_endTime);

    if (_isEditing) {
      widget.bloc.add(
        UpdateWorkingHourEvent(
          workingHourId: widget.existing!.id,
          weekday: _weekday,
          startTime: startStr,
          endTime: endStr,
          isActive: _isActive,
        ),
      );
    } else {
      widget.bloc.add(
        CreateWorkingHourEvent(
          weekday: _weekday,
          startTime: startStr,
          endTime: endStr,
          isActive: _isActive,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;

    return BlocProvider.value(
      value: widget.bloc,
      child: BlocConsumer<ProviderServicesBloc, ProviderServicesState>(
        listener: (context, state) {
          if (state is ProviderServiceActionSuccess) {
            if (ModalRoute.of(context)?.isCurrent == true) {
              Navigator.of(context).pop();
            }
          } else if (state is ProviderServiceActionError) {
            setState(() => _errorMessage = state.message);
          }
        },
        builder: (context, state) {
          final isSubmitting = state is ProviderServiceActionLoading;
          return SingleChildScrollView(
            padding: EdgeInsets.only(
              left: 20.w,
              right: 20.w,
              top: 14.h,
              bottom: MediaQuery.of(context).viewInsets.bottom + 24.h,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ProviderSheetHeader(
                  title: _isEditing
                      ? 'provider_services.edit_working_hour'.tr()
                      : 'provider_services.add_working_hour_btn'.tr(),
                  subtitle: 'provider_services.working_hour_form_subtitle'.tr(),
                ),
                if (_errorMessage != null) ...[
                  SizedBox(height: 10.h),
                  ProviderSheetErrorBanner(message: _errorMessage!),
                ],
                SizedBox(height: 16.h),
                Text(
                  'provider_services.select_weekday'.tr(),
                  style: textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 8.h),
                Wrap(
                  spacing: 8.w,
                  runSpacing: 8.h,
                  children: PersianWeekdays.orderedCodes.map((code) {
                    final selected = code == _weekday;
                    return ChoiceChip(
                      selected: selected,
                      onSelected: (_) => setState(() {
                        _errorMessage = null;
                        _weekday = code;
                      }),
                      label: Text(PersianWeekdays.nameOf(code)),
                      selectedColor: AppColors.primary500,
                      backgroundColor: cs.surfaceContainerLow,
                      labelStyle: textTheme.labelMedium?.copyWith(
                        color: selected ? Colors.white : cs.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                      showCheckmark: false,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                    );
                  }).toList(),
                ),
                SizedBox(height: 16.h),
                Row(
                  children: [
                    Expanded(
                      child: _TimePickerBox(
                        label: 'provider_services.start_time'.tr(),
                        value: WorkingHourModel.formatTimeOfDayPersian(
                          _startTime,
                        ),
                        onTap: () => _pickTime(isStart: true),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: _TimePickerBox(
                        label: 'provider_services.end_time'.tr(),
                        value: WorkingHourModel.formatTimeOfDayPersian(
                          _endTime,
                        ),
                        onTap: () => _pickTime(isStart: false),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10.h),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    'provider_services.working_hour_active_switch'.tr(),
                  ),
                  value: _isActive,
                  activeTrackColor: AppColors.primary500,
                  onChanged: (v) => setState(() {
                    _errorMessage = null;
                    _isActive = v;
                  }),
                ),
                SizedBox(height: 16.h),
                ProviderPrimaryButton(
                  label: _isEditing
                      ? 'save_changes'.tr()
                      : 'provider_services.create_working_hour_btn'.tr(),
                  isLoading: isSubmitting,
                  onPressed: _submit,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _TimePickerBox extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onTap;

  const _TimePickerBox({
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: cs.outlineVariant),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: textTheme.labelSmall?.copyWith(color: cs.onSurfaceVariant),
            ),
            SizedBox(height: 4.h),
            Row(
              children: [
                Icon(
                  Icons.access_time_rounded,
                  size: 18.r,
                  color: AppColors.primary500,
                ),
                SizedBox(width: 8.w),
                Text(
                  value,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: cs.onSurface,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
