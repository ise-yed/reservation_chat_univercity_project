import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// پوسته مشترک صفحات ورود و ثبت‌نام با اسکرول شرطی (وقتی محتوا از صفحه بلندتر شود)
class AuthScrollableShell extends StatefulWidget {
  final Widget header;
  final Widget body;

  const AuthScrollableShell({
    super.key,
    required this.header,
    required this.body,
  });

  @override
  State<AuthScrollableShell> createState() => _AuthScrollableShellState();
}

class _AuthScrollableShellState extends State<AuthScrollableShell> {
  bool _canScroll = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(24.w, 29.h, 24.w, 10.h),
          child: NotificationListener<ScrollMetricsNotification>(
            onNotification: (notification) {
              final canScroll = notification.metrics.maxScrollExtent > 0;
              if (canScroll != _canScroll) {
                setState(() => _canScroll = canScroll);
              }
              return false;
            },
            child: CustomScrollView(
              physics: _canScroll
                  ? const BouncingScrollPhysics()
                  : const NeverScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(child: widget.header),
                SliverFillRemaining(hasScrollBody: false, child: widget.body),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
