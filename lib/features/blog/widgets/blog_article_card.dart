import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:reservation_chat_univercity_project/core/widgets/app_cached_image.dart';
import 'package:reservation_chat_univercity_project/features/blog/service/model/blog_model.dart';
import 'package:reservation_chat_univercity_project/features/blog/widgets/blog_shared_widgets.dart';

/// کارت نمایش هر مقاله در صفحه فهرست مقالات
class BlogArticleCard extends StatelessWidget {
  final Blog blog;
  final VoidCallback onTap;

  const BlogArticleCard({super.key, required this.blog, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final imageUrl = blog.resolvedImageUrl;
    final dateText = formatBlogDate(context, blog.effectiveDateIso);
    final readingTimeText = formatBlogReadingTime(
      context,
      blog.readingTimeMinutes,
    );

    return Material(
      color: cs.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(16.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16.r),
        child: Container(
          padding: EdgeInsets.all(14.r),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: cs.outline, width: 1),
            boxShadow: [
              BoxShadow(
                color: cs.shadow.withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (blog.tags.isNotEmpty) ...[
                      BlogTagChip(label: blog.tags.first, compact: true),
                      SizedBox(height: 6.h),
                    ],
                    Text(
                      blog.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium?.copyWith(
                        fontSize: 14.5.sp,
                        height: 1.45,
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface,
                      ),
                    ),
                    if (blog.summary.trim().isNotEmpty) ...[
                      SizedBox(height: 5.h),
                      Text(
                        blog.summary.trim(),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                          height: 1.5,
                        ),
                      ),
                    ],
                    SizedBox(height: 10.h),
                    Row(
                      children: [
                        if (dateText.isNotEmpty) ...[
                          Icon(
                            Icons.calendar_today_rounded,
                            size: 13.r,
                            color: cs.onSurfaceVariant,
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            dateText,
                            style: textTheme.titleSmall?.copyWith(
                              color: cs.onSurfaceVariant,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(width: 10.w),
                        ],
                        Icon(
                          Icons.schedule_rounded,
                          size: 13.r,
                          color: cs.onSurfaceVariant,
                        ),
                        SizedBox(width: 4.w),
                        Flexible(
                          child: Text(
                            readingTimeText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.titleSmall?.copyWith(
                              color: cs.onSurfaceVariant,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(width: 12.w),
              ClipRRect(
                borderRadius: BorderRadius.circular(12.r),
                child: SizedBox(
                  width: 96.w,
                  height: 96.w,
                  child: imageUrl != null
                      ? AppCachedImage(
                          url: imageUrl,
                          width: 96.w,
                          height: 96.w,
                          fit: BoxFit.cover,
                        )
                      : Container(
                          color: cs.surfaceContainerLow,
                          alignment: Alignment.center,
                          child: Icon(
                            Icons.article_outlined,
                            size: 30.r,
                            color: cs.primary.withValues(alpha: 0.65),
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
