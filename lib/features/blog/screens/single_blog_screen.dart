import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:reservation_chat_univercity_project/core/widgets/app_cached_image.dart';
import 'package:reservation_chat_univercity_project/core/widgets/reminders_appbar_widget.dart';
import 'package:reservation_chat_univercity_project/features/blog/service/model/blog_model.dart';
import 'package:reservation_chat_univercity_project/features/blog/widgets/blog_article_content.dart';
import 'package:reservation_chat_univercity_project/features/blog/widgets/blog_shared_widgets.dart';

class SingleBlogScreen extends StatelessWidget {
  final Blog singleBlog;

  const SingleBlogScreen({super.key, required this.singleBlog});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final imageUrl = singleBlog.resolvedImageUrl;
    final dateText = formatBlogDate(context, singleBlog.effectiveDateIso);
    final readingTimeText = formatBlogReadingTime(
      context,
      singleBlog.readingTimeMinutes,
    );
    final authorName =
        (singleBlog.author != null &&
            singleBlog.author!.displayName.trim().isNotEmpty)
        ? singleBlog.author!.displayName
        : 'blog.author_fallback'.tr();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            RemindersAppbarWidget(
              title: 'blog.article_detail',
              leadingIcon: BlogAppBarBackButton(),
            ),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 40.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (imageUrl != null) ...[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(18.r),
                        child: SizedBox(
                          height: 220.h,
                          width: double.infinity,
                          child: AppCachedImage(
                            url: imageUrl,
                            width: double.infinity,
                            height: 220.h,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      SizedBox(height: 18.h),
                    ],
                    if (singleBlog.tags.isNotEmpty) ...[
                      Wrap(
                        spacing: 6.w,
                        runSpacing: 6.h,
                        children: singleBlog.tags
                            .map((tag) => BlogTagChip(label: tag))
                            .toList(),
                      ),
                      SizedBox(height: 12.h),
                    ],
                    Text(
                      singleBlog.title,
                      style: textTheme.bodyLarge?.copyWith(
                        fontSize: 19.sp,
                        height: 1.5,
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface,
                      ),
                      textAlign: TextAlign.start,
                    ),
                    SizedBox(height: 12.h),
                    BlogMetaBanner(
                      authorName: authorName,
                      dateText: dateText,
                      readingTimeText: readingTimeText,
                    ),
                    if (singleBlog.summary.trim().isNotEmpty) ...[
                      SizedBox(height: 16.h),
                      BlogSummaryCard(summary: singleBlog.summary),
                    ],
                    SizedBox(height: 20.h),
                    BlogContentBlocksView(rawContent: singleBlog.content),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
