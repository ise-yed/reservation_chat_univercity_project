import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:reservation_chat_univercity_project/core/themes/app_colors.dart';
import 'package:reservation_chat_univercity_project/features/home/services/model/home_models.dart';

/// کارت اطلاعات پزشک با قابلیت باز و بسته کردن بیوگرافی
class BookingDoctorInfoCard extends StatefulWidget {
  final ProviderProfileModel provider;
  final String? fallbackDoctorName;
  final String? fallbackSpecialty;

  const BookingDoctorInfoCard({
    super.key,
    required this.provider,
    this.fallbackDoctorName,
    this.fallbackSpecialty,
  });

  @override
  State<BookingDoctorInfoCard> createState() => _BookingDoctorInfoCardState();
}

class _BookingDoctorInfoCardState extends State<BookingDoctorInfoCard> {
  bool _isBioExpanded = false;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final provider = widget.provider;

    final doctorName = provider.displayName.isNotEmpty
        ? provider.displayName
        : (widget.fallbackDoctorName ?? '');
    final specialty = provider.specialtiesTitle.isNotEmpty
        ? provider.specialtiesTitle
        : (widget.fallbackSpecialty ?? '');
    final String initial = provider.user.fullName.trim().isNotEmpty
        ? provider.user.fullName.trim().substring(0, 1)
        : 'booking.default_doctor_initial'.tr();
    final String bioText = provider.bio.trim();

    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.text200Light),
        boxShadow: [
          BoxShadow(
            color: AppColors.text700Light.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 76.r,
                height: 76.r,
                decoration: BoxDecoration(
                  color: AppColors.primary50,
                  borderRadius: BorderRadius.circular(16.r),
                ),
                alignment: Alignment.center,
                child: Text(
                  initial,
                  style: textTheme.headlineMedium?.copyWith(
                    fontSize: 26.sp,
                    color: AppColors.primary500,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              SizedBox(width: 14.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            doctorName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodyLarge?.copyWith(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.w700,
                              color: cs.onSurface,
                            ),
                          ),
                        ),
                        SizedBox(width: 4.w),
                        Icon(
                          Icons.verified_rounded,
                          size: 18.r,
                          color: AppColors.primary500,
                        ),
                      ],
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      specialty,
                      style: textTheme.titleMedium?.copyWith(
                        fontSize: 13.5.sp,
                        color: AppColors.primary500,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (provider.organization.name.isNotEmpty) ...[
                      SizedBox(height: 6.h),
                      Row(
                        children: [
                          Icon(
                            Icons.apartment_rounded,
                            size: 15.r,
                            color: cs.onSurfaceVariant,
                          ),
                          SizedBox(width: 4.w),
                          Expanded(
                            child: Text(
                              provider.clinicDisplayTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (bioText.isNotEmpty) ...[
            SizedBox(height: 14.h),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  bioText,
                  maxLines: _isBioExpanded ? null : 2,
                  overflow: _isBioExpanded
                      ? TextOverflow.visible
                      : TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    color: cs.onSurfaceVariant,
                    height: 1.65,
                  ),
                ),
                if (bioText.length > 100) ...[
                  SizedBox(height: 4.h),
                  InkWell(
                    borderRadius: BorderRadius.circular(6.r),
                    onTap: () {
                      setState(() => _isBioExpanded = !_isBioExpanded);
                    },
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 2.h),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _isBioExpanded
                                ? 'booking.collapse_bio'.tr()
                                : 'booking.expand_bio'.tr(),
                            style: textTheme.labelMedium?.copyWith(
                              color: AppColors.primary500,
                            ),
                          ),
                          SizedBox(width: 2.w),
                          Icon(
                            _isBioExpanded
                                ? Icons.expand_less_rounded
                                : Icons.expand_more_rounded,
                            size: 16.r,
                            color: AppColors.primary500,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// باکس نبود خدمت فعال برای پزشک
class BookingNoOfferingsBox extends StatelessWidget {
  const BookingNoOfferingsBox({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: EdgeInsets.all(20.r),
      margin: EdgeInsets.only(bottom: 16.h),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.text200Light),
      ),
      alignment: Alignment.center,
      child: Text(
        'booking.no_offerings'.tr(),
        style: textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
      ),
    );
  }
}
