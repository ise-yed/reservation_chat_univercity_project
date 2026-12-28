import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart' as ui;
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:reservation_chat_univercity_project/core/widgets/app_cached_image.dart';
import 'package:reservation_chat_univercity_project/core/widgets/reminders_appbar_widget.dart';
import 'package:reservation_chat_univercity_project/features/appointments/service/model/appointment_models.dart';
import 'package:reservation_chat_univercity_project/features/blog/service/model/blog_model.dart';
import 'package:shamsi_date/shamsi_date.dart';

class SingleBlogScreen extends StatelessWidget {
  final Blog singleBlog;

  const SingleBlogScreen({super.key, required this.singleBlog});

  String _formatDate(BuildContext context, String? isoString) {
    if (isoString == null || isoString.isEmpty) return '';
    final dt = DateTime.tryParse(isoString)?.toLocal();
    if (dt == null) return '';

    final bool isFa = context.locale.languageCode == 'fa';
    if (isFa) {
      final j = Jalali.fromDateTime(dt);
      final raw =
          '${j.year}/${j.month.toString().padLeft(2, '0')}/${j.day.toString().padLeft(2, '0')}';
      return toPersianDigits(raw);
    }
    return DateFormat('MMM d, yyyy', 'en').format(dt);
  }

  /// Converts plain text or basic HTML (<p>, <br>, <h1>-<h3>, <li>, <b>)
  /// into clean readable paragraphs without requiring an external HTML package.
  List<_ArticleBlock> _parseContentBlocks(String raw) {
    if (raw.trim().isEmpty) return const [];

    String normalized = raw
        .replaceAll('\r\n', '\n')
        .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'&nbsp;', caseSensitive: false), ' ')
        .replaceAll(RegExp(r'&zwnj;', caseSensitive: false), '\u200C')
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'");

    // Insert block markers around common HTML block elements
    normalized = normalized
        .replaceAllMapped(
          RegExp(
            r'<h[1-3][^>]*>(.*?)</h[1-3]>',
            caseSensitive: false,
            dotAll: true,
          ),
          (m) => '\n__HEADING__${m.group(1) ?? ''}\n',
        )
        .replaceAllMapped(
          RegExp(r'<li[^>]*>(.*?)</li>', caseSensitive: false, dotAll: true),
          (m) => '\n__BULLET__${m.group(1) ?? ''}\n',
        )
        .replaceAll(RegExp(r'</p>', caseSensitive: false), '\n\n')
        .replaceAll(RegExp(r'<[^>]+>'), '');

    final lines = normalized.split('\n');
    final blocks = <_ArticleBlock>[];

    for (final rawLine in lines) {
      final line = rawLine.trim();
      if (line.isEmpty) continue;
      if (line.startsWith('__HEADING__')) {
        final text = line.replaceFirst('__HEADING__', '').trim();
        if (text.isNotEmpty) {
          blocks.add(_ArticleBlock(type: _BlockType.heading, text: text));
        }
      } else if (line.startsWith('__BULLET__')) {
        final text = line.replaceFirst('__BULLET__', '').trim();
        if (text.isNotEmpty) {
          blocks.add(_ArticleBlock(type: _BlockType.bullet, text: text));
        }
      } else {
        blocks.add(_ArticleBlock(type: _BlockType.paragraph, text: line));
      }
    }
    return blocks;
  }

  @override
  Widget build(BuildContext context) {
    final bool isRTL = Directionality.of(context) == ui.TextDirection.rtl;
    final bool isFa = context.locale.languageCode == 'fa';
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final imageUrl = singleBlog.resolvedImageUrl;
    final dateText = _formatDate(context, singleBlog.effectiveDateIso);
    final readingMinutes = isFa
        ? toPersianDigits(singleBlog.readingTimeMinutes.toString())
        : singleBlog.readingTimeMinutes.toString();
    final readingTimeText = 'blog.reading_time'.tr(
      namedArgs: {'minutes': readingMinutes},
    );
    final authorName =
        (singleBlog.author != null &&
            singleBlog.author!.displayName.trim().isNotEmpty)
        ? singleBlog.author!.displayName
        : 'blog.author_fallback'.tr();
    final blocks = _parseContentBlocks(singleBlog.content);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            RemindersAppbarWidget(
              title: 'blog.article_detail',
              leadingIcon: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.pop(context),
                child: RotatedBox(
                  quarterTurns: isRTL ? 0 : 2,
                  child: SvgPicture.asset(
                    'assets/icons/arrow-right.svg',
                    width: 24.w,
                    height: 24.h,
                    colorFilter: ColorFilter.mode(
                      cs.onSurface,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
              ),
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
                            .map(
                              (tag) => Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 10.w,
                                  vertical: 4.h,
                                ),
                                decoration: BoxDecoration(
                                  color: cs.primary.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(50.r),
                                ),
                                child: Text(
                                  tag,
                                  style: textTheme.labelMedium?.copyWith(
                                    color: cs.primary,
                                    fontSize: 11.5.sp,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            )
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
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 10.h,
                      ),
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Wrap(
                        spacing: 14.w,
                        runSpacing: 6.h,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          _MetaItem(
                            icon: Icons.person_outline_rounded,
                            label: authorName,
                          ),
                          if (dateText.isNotEmpty)
                            _MetaItem(
                              icon: Icons.calendar_today_rounded,
                              label: dateText,
                            ),
                          _MetaItem(
                            icon: Icons.schedule_rounded,
                            label: readingTimeText,
                          ),
                        ],
                      ),
                    ),
                    if (singleBlog.summary.trim().isNotEmpty) ...[
                      SizedBox(height: 16.h),
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(14.r),
                        decoration: BoxDecoration(
                          color: cs.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(14.r),
                          border: Border.all(color: cs.outline),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'blog.summary_label'.tr(),
                              style: textTheme.labelMedium?.copyWith(
                                color: cs.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              singleBlog.summary.trim(),
                              style: textTheme.bodyMedium?.copyWith(
                                color: cs.onSurfaceVariant,
                                height: 1.7,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    SizedBox(height: 20.h),
                    ...blocks.map((block) {
                      switch (block.type) {
                        case _BlockType.heading:
                          return Padding(
                            padding: EdgeInsets.only(top: 10.h, bottom: 6.h),
                            child: Text(
                              block.text,
                              style: textTheme.headlineMedium?.copyWith(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w700,
                                color: cs.onSurface,
                                height: 1.5,
                              ),
                            ),
                          );
                        case _BlockType.bullet:
                          return Padding(
                            padding: EdgeInsets.only(bottom: 8.h),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: EdgeInsets.only(top: 7.h),
                                  child: Container(
                                    width: 6.r,
                                    height: 6.r,
                                    decoration: BoxDecoration(
                                      color: cs.primary,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ),
                                SizedBox(width: 8.w),
                                Expanded(
                                  child: SelectableText(
                                    block.text,
                                    style: textTheme.bodyMedium?.copyWith(
                                      color: cs.onSurface,
                                      fontSize: 14.sp,
                                      height: 1.85,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        case _BlockType.paragraph:
                          return Padding(
                            padding: EdgeInsets.only(bottom: 12.h),
                            child: SelectableText(
                              block.text,
                              style: textTheme.bodyMedium?.copyWith(
                                color: cs.onSurface,
                                fontSize: 14.sp,
                                height: 1.9,
                              ),
                            ),
                          );
                      }
                    }),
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

class _MetaItem extends StatelessWidget {
  final IconData icon;
  final String label;

  const _MetaItem({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15.r, color: cs.primary),
        SizedBox(width: 5.w),
        Text(
          label,
          style: textTheme.bodySmall?.copyWith(
            color: cs.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

enum _BlockType { heading, bullet, paragraph }

class _ArticleBlock {
  final _BlockType type;
  final String text;

  const _ArticleBlock({required this.type, required this.text});
}
