import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:reservation_chat_univercity_project/core/themes/app_colors.dart';
import 'package:reservation_chat_univercity_project/features/appointments/bloc/appointments_bloc.dart';
import 'package:reservation_chat_univercity_project/features/appointments/service/model/appointment_models.dart';
import 'package:reservation_chat_univercity_project/features/home/services/model/home_models.dart';

/// فوتر چسبان پایین صفحه رزرو نوبت
class BookingStickyBottomBar extends StatelessWidget {
  final OfferingModel offering;
  final BookingJalaliDay selectedDay;
  final AvailableSlotModel? selectedSlot;
  final VoidCallback onBookTap;

  const BookingStickyBottomBar({
    super.key,
    required this.offering,
    required this.selectedDay,
    required this.selectedSlot,
    required this.onBookTap,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest.withValues(alpha: 0.97),
        boxShadow: [
          BoxShadow(
            color: AppColors.text700Light.withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'booking.payable_amount'.tr(),
                        style: textTheme.titleSmall?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            selectedSlot?.priceFormatted ??
                                offering.priceFormatted,
                            style: textTheme.bodyLarge?.copyWith(
                              fontSize: 20.sp,
                              fontWeight: FontWeight.w700,
                              color: cs.onSurface,
                            ),
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            'toman'.tr(),
                            style: textTheme.titleSmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(width: 16.w),
                  Expanded(
                    child: BlocBuilder<AppointmentsBloc, AppointmentsState>(
                      buildWhen: (prev, curr) =>
                          curr is CreateAppointmentLoadingState ||
                          curr is CreateAppointmentSuccessState ||
                          curr is CreateAppointmentFailedState,
                      builder: (context, submitState) {
                        final isSubmitting =
                            submitState is CreateAppointmentLoadingState;

                        return SizedBox(
                          height: 48.h,
                          child: ElevatedButton(
                            onPressed: (selectedSlot == null || isSubmitting)
                                ? null
                                : onBookTap,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary500,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                            ),
                            child: isSubmitting
                                ? SizedBox(
                                    width: 22.r,
                                    height: 22.r,
                                    child: const CircularProgressIndicator(
                                      strokeWidth: 2.2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.lock_outline_rounded,
                                        size: 18.r,
                                      ),
                                      SizedBox(width: 6.w),
                                      Flexible(
                                        child: Text(
                                          'booking.book_appointment_btn'.tr(),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: textTheme.titleMedium
                                              ?.copyWith(
                                                color: Colors.white,
                                                fontWeight: FontWeight.w700,
                                              ),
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
              SizedBox(height: 6.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.verified_user_rounded,
                    size: 14.r,
                    color: AppColors.green,
                  ),
                  SizedBox(width: 4.w),
                  Flexible(
                    child: Text(
                      selectedSlot != null
                          ? 'booking.booking_summary_selected'.tr(
                              namedArgs: {
                                'date': selectedDay.fullDisplayTitle,
                                'time': selectedSlot!.timeLabel,
                              },
                            )
                          : 'booking.select_slot_prompt'.tr(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleSmall?.copyWith(
                        fontSize: 10.5.sp,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// نمایش باتم‌شیت تأیید نهایی و انتخاب روش پرداخت؛ در صورت تأیید روش پرداخت برگردانده می‌شود.
Future<PaymentMethodType?> showBookingConfirmationSheet({
  required BuildContext context,
  required ProviderProfileModel provider,
  required OfferingModel offering,
  required BookingJalaliDay day,
  required AvailableSlotModel slot,
  required PaymentMethodType initialPaymentMethod,
}) {
  final cs = Theme.of(context).colorScheme;
  return showModalBottomSheet<PaymentMethodType>(
    context: context,
    backgroundColor: cs.surfaceContainerLowest,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
    ),
    builder: (_) => BookingConfirmationSheet(
      provider: provider,
      offering: offering,
      day: day,
      slot: slot,
      initialPaymentMethod: initialPaymentMethod,
    ),
  );
}

class BookingConfirmationSheet extends StatefulWidget {
  final ProviderProfileModel provider;
  final OfferingModel offering;
  final BookingJalaliDay day;
  final AvailableSlotModel slot;
  final PaymentMethodType initialPaymentMethod;

  const BookingConfirmationSheet({
    super.key,
    required this.provider,
    required this.offering,
    required this.day,
    required this.slot,
    required this.initialPaymentMethod,
  });

  @override
  State<BookingConfirmationSheet> createState() =>
      _BookingConfirmationSheetState();
}

class _BookingConfirmationSheetState extends State<BookingConfirmationSheet> {
  late PaymentMethodType _selectedMethod;

  bool get _isOnlineVisit =>
      widget.offering.visitMode == VisitModeType.onlineChat;

  @override
  void initState() {
    super.initState();
    _selectedMethod = _isOnlineVisit
        ? PaymentMethodType.online
        : widget.initialPaymentMethod;
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: EdgeInsets.all(20.r),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'booking.confirm_sheet_title'.tr(),
            style: textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 12.h),
          Text(
            'booking.confirm_sheet_details'.tr(
              namedArgs: {
                'doctor': widget.provider.displayName,
                'offering': widget.offering.title,
                'date': widget.day.fullDisplayTitle,
                'time': widget.slot.timeLabel,
                'price': widget.slot.priceFormatted,
              },
            ),
            style: textTheme.bodyMedium?.copyWith(
              color: cs.onSurfaceVariant,
              height: 1.8,
            ),
          ),
          if (!_isOnlineVisit) ...[
            SizedBox(height: 14.h),
            Text(
              'booking.select_payment_method'.tr(),
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 8.h),
            Row(
              children: [
                Expanded(
                  child: _PaymentMethodOption(
                    title: 'booking.payment_online'.tr(),
                    icon: Icons.credit_card_rounded,
                    isSelected: _selectedMethod == PaymentMethodType.online,
                    onTap: () {
                      setState(
                        () => _selectedMethod = PaymentMethodType.online,
                      );
                    },
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: _PaymentMethodOption(
                    title: 'booking.payment_in_person'.tr(),
                    icon: Icons.payments_outlined,
                    isSelected: _selectedMethod == PaymentMethodType.inPerson,
                    onTap: () {
                      setState(
                        () => _selectedMethod = PaymentMethodType.inPerson,
                      );
                    },
                  ),
                ),
              ],
            ),
          ],
          SizedBox(height: 18.h),
          SizedBox(
            height: 48.h,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context, _selectedMethod),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary500,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              child: Text(
                _selectedMethod == PaymentMethodType.online
                    ? 'booking.confirm_and_pay_btn'.tr()
                    : 'booking.confirm_and_book_btn'.tr(),
                style: textTheme.headlineMedium?.copyWith(
                  fontSize: 14.sp,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentMethodOption extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _PaymentMethodOption({
    required this.title,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;

    return InkWell(
      borderRadius: BorderRadius.circular(12.r),
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 10.w),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary50 : cs.surfaceContainerLow,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: isSelected ? AppColors.primary500 : AppColors.text200Light,
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18.r,
              color: isSelected ? AppColors.primary500 : cs.onSurfaceVariant,
            ),
            SizedBox(width: 6.w),
            Flexible(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.labelMedium?.copyWith(
                  color: isSelected ? AppColors.primary500 : cs.onSurface,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
