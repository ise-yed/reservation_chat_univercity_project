import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:reservation_chat_univercity_project/core/widgets/reminders_appbar_widget.dart';

class PremiumPolicyScreen extends StatefulWidget {
  const PremiumPolicyScreen({super.key});

  @override
  State<PremiumPolicyScreen> createState() => _PremiumPolicyScreenState();
}

class _PremiumPolicyScreenState extends State<PremiumPolicyScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: SingleChildScrollView(
            child: Column(
              children: [
                Column(
                  children: [
                    RemindersAppbarWidget(
                      horizontalPadding: 0,
                      title: "premium_rules",
                      trailingIcon: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          Navigator.pop(context);
                        },
                        child: SvgPicture.asset(
                          "assets/icons/remove.svg",
                          width: 24.w,
                          height: 24.h,
                          colorFilter: ColorFilter.mode(
                            Theme.of(context).colorScheme.onSurface,
                            BlendMode.srcIn,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 12.h),
                  ],
                ),
                Text(
                  'متن قوانین',
                  style: Theme.of(context).textTheme.headlineMedium!
                      .copyWith(height: 1.7.h),
                  textAlign: TextAlign.justify,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
