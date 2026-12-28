import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:reservation_chat_univercity_project/features/home/services/model/home_models.dart';
import 'package:reservation_chat_univercity_project/features/provider_services/bloc/provider_services_bloc.dart';
import 'package:reservation_chat_univercity_project/features/provider_services/widgets/provider_service_shared_widgets.dart';

/// باتم‌شیت ویرایش عنوان تخصصی، بیوگرافی و مدت اسلات پیش‌فرض پزشک
class ProviderSettingsSheet extends StatefulWidget {
  final ProviderServicesBloc bloc;
  final ProviderProfileModel profile;

  const ProviderSettingsSheet({
    super.key,
    required this.bloc,
    required this.profile,
  });

  @override
  State<ProviderSettingsSheet> createState() => _ProviderSettingsSheetState();
}

class _ProviderSettingsSheetState extends State<ProviderSettingsSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _durationController;
  late final TextEditingController _bioController;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.profile.title);
    _durationController = TextEditingController(
      text: widget.profile.defaultSlotDurationMinutes.toString(),
    );
    _bioController = TextEditingController(text: widget.profile.bio);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _durationController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _errorMessage = null);
    widget.bloc.add(
      UpdateProviderScheduleSettingsEvent(
        title: _titleController.text.trim(),
        bio: _bioController.text.trim(),
        defaultSlotDurationMinutes: int.parse(_durationController.text.trim()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ProviderSheetHeader(
                    title: 'provider_services.profile_schedule_settings_title'
                        .tr(),
                    subtitle: widget.profile.clinicDisplayTitle,
                  ),
                  if (_errorMessage != null) ...[
                    SizedBox(height: 10.h),
                    ProviderSheetErrorBanner(message: _errorMessage!),
                  ],
                  SizedBox(height: 14.h),
                  TextFormField(
                    controller: _titleController,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: 'provider_services.professional_title_label'
                          .tr(),
                      hintText: 'provider_services.professional_title_hint'
                          .tr(),
                    ),
                  ),
                  SizedBox(height: 12.h),
                  TextFormField(
                    controller: _durationController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: InputDecoration(
                      labelText: 'provider_services.base_slot_duration_label'
                          .tr(),
                      helperText: 'provider_services.base_slot_duration_helper'
                          .tr(),
                    ),
                    validator: (value) {
                      final parsed = int.tryParse(value?.trim() ?? '');
                      if (parsed == null || parsed < 1 || parsed > 480) {
                        return 'provider_services.slot_duration_range_error'
                            .tr();
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 12.h),
                  TextFormField(
                    controller: _bioController,
                    maxLines: 3,
                    minLines: 2,
                    decoration: InputDecoration(
                      labelText: 'provider_services.doctor_bio_label'.tr(),
                    ),
                  ),
                  SizedBox(height: 16.h),
                  ProviderPrimaryButton(
                    label: 'provider_services.save_settings_btn'.tr(),
                    isLoading: isSubmitting,
                    onPressed: _submit,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
