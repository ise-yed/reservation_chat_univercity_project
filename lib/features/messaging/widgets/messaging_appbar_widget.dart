import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:reservation_chat_univercity_project/core/utils/search_box_widget.dart';
import 'package:reservation_chat_univercity_project/core/widgets/reminders_appbar_widget.dart';
import 'package:reservation_chat_univercity_project/features/messaging/widgets/chat_shared_widgets.dart';

/// هدر و جعبه جستجوی صفحه فهرست مکالمات
class MessagingAppbarWidget extends StatelessWidget {
  final String appbarTitle;
  final bool haveBackButton;
  final bool haveFilter;
  final VoidCallback? onCloseTapSearch;
  final VoidCallback? onFilterTapSearch;
  final TextEditingController searchTextEditingController;
  final ValueChanged<String>? onChangedSearch;

  const MessagingAppbarWidget({
    super.key,
    required this.appbarTitle,
    required this.searchTextEditingController,
    this.haveFilter = false,
    this.haveBackButton = false,
    this.onCloseTapSearch,
    this.onFilterTapSearch,
    this.onChangedSearch,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: EdgeInsets.fromLTRB(24.w, kIsWeb ? 10.h : 24.w, 24.w, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RemindersAppbarWidget(
            titleAppbar: textTheme.headlineMedium?.copyWith(fontSize: 17.5.sp),
            horizontalPadding: 0,
            title: appbarTitle,
            leadingIcon: haveBackButton
                ? ChatBackButton(onTap: () => Navigator.pop(context))
                : null,
          ),
          SizedBox(height: 6.h),
          SearchBoxWidget(
            haveFilter: haveFilter,
            onChanged: onChangedSearch,
            onCloseTap: onCloseTapSearch,
            onFilterTap: onFilterTapSearch,
            controller: searchTextEditingController,
            backColor: cs.shadow,
            margin: EdgeInsets.zero,
          ),
          SizedBox(height: 18.h),
        ],
      ),
    );
  }
}
