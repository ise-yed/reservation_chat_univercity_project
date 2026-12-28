import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:reservation_chat_univercity_project/core/themes/app_colors.dart';
import 'package:reservation_chat_univercity_project/features/appointments/service/model/appointment_models.dart';
import 'package:reservation_chat_univercity_project/features/home/services/model/home_models.dart';
import 'package:reservation_chat_univercity_project/features/provider_services/bloc/provider_services_bloc.dart';
import 'package:reservation_chat_univercity_project/features/provider_services/service/model/provider_services_models.dart';
import 'package:reservation_chat_univercity_project/features/provider_services/widgets/provider_service_shared_widgets.dart';

/// باتم‌شیت ساخت یا ویرایش خدمت پزشک
class OfferingFormSheet extends StatefulWidget {
  final ProviderServicesBloc bloc;
  final List<CategoryModel> categories;
  final int defaultDurationMinutes;
  final ProviderOfferingModel? existing;

  const OfferingFormSheet({
    super.key,
    required this.bloc,
    required this.categories,
    required this.defaultDurationMinutes,
    this.existing,
  });

  @override
  State<OfferingFormSheet> createState() => _OfferingFormSheetState();
}

class _OfferingFormSheetState extends State<OfferingFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _priceController;
  late final TextEditingController _durationController;
  late final TextEditingController _bufferBeforeController;
  late final TextEditingController _bufferAfterController;

  late VisitModeType _visitMode;
  String? _selectedSpecialtyId;
  late bool _requiresApproval;
  late bool _isActive;
  String? _errorMessage;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final item = widget.existing;
    _titleController = TextEditingController(text: item?.title ?? '');
    _descriptionController = TextEditingController(
      text: item?.description ?? '',
    );
    _priceController = TextEditingController(
      text: item != null ? item.priceValue.toInt().toString() : '0',
    );
    _durationController = TextEditingController(
      text: (item?.durationMinutes ?? widget.defaultDurationMinutes).toString(),
    );
    _bufferBeforeController = TextEditingController(
      text: (item?.bufferBeforeMinutes ?? 0).toString(),
    );
    _bufferAfterController = TextEditingController(
      text: (item?.bufferAfterMinutes ?? 0).toString(),
    );

    _visitMode = item?.visitMode ?? VisitModeType.inPerson;
    final existingSpecId = item?.specialty?.id;
    _selectedSpecialtyId = widget.categories.any((c) => c.id == existingSpecId)
        ? existingSpecId
        : null;
    _requiresApproval = item?.requiresApproval ?? false;
    _isActive = item?.isActive ?? true;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _durationController.dispose();
    _bufferBeforeController.dispose();
    _bufferAfterController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _errorMessage = null);

    final payload = OfferingFormPayload(
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      visitMode: _visitMode,
      specialtyId: _selectedSpecialtyId,
      durationMinutes: int.parse(_durationController.text.trim()),
      bufferBeforeMinutes:
          int.tryParse(_bufferBeforeController.text.trim()) ?? 0,
      bufferAfterMinutes: int.tryParse(_bufferAfterController.text.trim()) ?? 0,
      price: int.tryParse(_priceController.text.trim()) ?? 0,
      requiresApproval: _requiresApproval,
      isActive: _isActive,
    );

    if (_isEditing) {
      widget.bloc.add(
        UpdateOfferingEvent(offeringId: widget.existing!.id, payload: payload),
      );
    } else {
      widget.bloc.add(CreateOfferingEvent(payload: payload));
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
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
          final cs = Theme.of(context).colorScheme;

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
                    title: _isEditing
                        ? 'provider_services.edit_offering_title'.tr()
                        : 'provider_services.create_offering_title'.tr(),
                    subtitle: 'provider_services.offering_form_subtitle'.tr(),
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
                      labelText: 'provider_services.offering_title_label'.tr(),
                      hintText: 'provider_services.offering_title_hint'.tr(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'provider_services.offering_title_required'.tr();
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 14.h),
                  Text(
                    'provider_services.visit_mode_label'.tr(),
                    style: textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  SegmentedButton<VisitModeType>(
                    segments: [
                      ButtonSegment<VisitModeType>(
                        value: VisitModeType.inPerson,
                        icon: const Icon(Icons.location_on_outlined),
                        label: Text('appointments.mode_in_person'.tr()),
                      ),
                      ButtonSegment<VisitModeType>(
                        value: VisitModeType.onlineChat,
                        icon: const Icon(Icons.chat_bubble_outline_rounded),
                        label: Text(
                          'provider_services.mode_online_consultation'.tr(),
                        ),
                      ),
                    ],
                    selected: {_visitMode},
                    onSelectionChanged: (selection) {
                      setState(() => _visitMode = selection.first);
                    },
                  ),
                  if (widget.categories.isNotEmpty) ...[
                    SizedBox(height: 14.h),
                    DropdownButtonFormField<String?>(
                      initialValue: _selectedSpecialtyId,
                      decoration: InputDecoration(
                        labelText: 'provider_services.related_specialty_label'
                            .tr(),
                      ),
                      items: [
                        DropdownMenuItem<String?>(
                          value: null,
                          child: Text(
                            'provider_services.no_specialty_category'.tr(),
                          ),
                        ),
                        ...widget.categories.map(
                          (cat) => DropdownMenuItem<String?>(
                            value: cat.id,
                            child: Text(cat.name),
                          ),
                        ),
                      ],
                      onChanged: (value) {
                        setState(() => _selectedSpecialtyId = value);
                      },
                    ),
                  ],
                  SizedBox(height: 14.h),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _priceController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          decoration: InputDecoration(
                            labelText: 'provider_services.price_toman_label'
                                .tr(),
                            hintText: 'provider_services.price_free_hint'.tr(),
                          ),
                          validator: (value) {
                            final parsed = int.tryParse(value?.trim() ?? '');
                            if (parsed == null || parsed < 0) {
                              return 'provider_services.invalid_price_error'
                                  .tr();
                            }
                            return null;
                          },
                        ),
                      ),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: TextFormField(
                          controller: _durationController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          decoration: InputDecoration(
                            labelText:
                                'provider_services.duration_minutes_label'.tr(),
                          ),
                          validator: (value) {
                            final parsed = int.tryParse(value?.trim() ?? '');
                            if (parsed == null || parsed < 1 || parsed > 480) {
                              return 'provider_services.duration_range_error'
                                  .tr();
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12.h),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _bufferBeforeController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          decoration: InputDecoration(
                            labelText: 'provider_services.buffer_before_label'
                                .tr(),
                            suffixText: 'minute'.tr(),
                          ),
                          validator: _validateBuffer,
                        ),
                      ),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: TextFormField(
                          controller: _bufferAfterController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          decoration: InputDecoration(
                            labelText: 'provider_services.buffer_after_label'
                                .tr(),
                            suffixText: 'minute'.tr(),
                          ),
                          validator: _validateBuffer,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12.h),
                  TextFormField(
                    controller: _descriptionController,
                    maxLines: 3,
                    minLines: 2,
                    decoration: InputDecoration(
                      labelText: 'provider_services.offering_desc_label'.tr(),
                      hintText: 'provider_services.offering_desc_hint'.tr(),
                    ),
                  ),
                  SizedBox(height: 8.h),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: Text('provider_services.manual_approval_title'.tr()),
                    subtitle: Text(
                      'provider_services.manual_approval_subtitle'.tr(),
                      style: textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                    value: _requiresApproval,
                    activeTrackColor: AppColors.primary500,
                    onChanged: (v) => setState(() => _requiresApproval = v),
                  ),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      'provider_services.offering_active_switch'.tr(),
                    ),
                    value: _isActive,
                    activeTrackColor: AppColors.primary500,
                    onChanged: (v) => setState(() => _isActive = v),
                  ),
                  SizedBox(height: 16.h),
                  ProviderPrimaryButton(
                    label: _isEditing
                        ? 'save_changes'.tr()
                        : 'provider_services.create_offering_btn'.tr(),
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

  String? _validateBuffer(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    final parsed = int.tryParse(trimmed);
    if (parsed == null || parsed < 0 || parsed > 240) {
      return 'provider_services.buffer_range_error'.tr();
    }
    return null;
  }
}
