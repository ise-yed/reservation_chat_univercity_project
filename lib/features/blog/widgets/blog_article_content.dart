import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// نوار متادیتای مقاله (نویسنده، تاریخ انتشار، مدت مطالعه)
class BlogMetaBanner extends StatelessWidget {
  final String authorName;
  final String dateText;
  final String readingTimeText;

  const BlogMetaBanner({
    super.key,
    required this.authorName,
    required this.dateText,
    required this.readingTimeText,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Wrap(
        spacing: 14.w,
        runSpacing: 6.h,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          _BlogMetaItem(icon: Icons.person_outline_rounded, label: authorName),
          if (dateText.isNotEmpty)
            _BlogMetaItem(icon: Icons.calendar_today_rounded, label: dateText),
          _BlogMetaItem(icon: Icons.schedule_rounded, label: readingTimeText),
        ],
      ),
    );
  }
}

class _BlogMetaItem extends StatelessWidget {
  final IconData icon;
  final String label;

  const _BlogMetaItem({required this.icon, required this.label});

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

/// باکس خلاصه مقاله در ابتدای متن
class BlogSummaryCard extends StatelessWidget {
  final String summary;

  const BlogSummaryCard({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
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
            summary.trim(),
            style: textTheme.bodyMedium?.copyWith(
              color: cs.onSurfaceVariant,
              height: 1.7,
            ),
          ),
        ],
      ),
    );
  }
}

/// تبدیل متن ساده یا HTML پایه (<p>, <br>, <h1>-<h3>, <li>) به بلوک‌های خوانا
class BlogContentBlocksView extends StatelessWidget {
  final String rawContent;

  const BlogContentBlocksView({super.key, required this.rawContent});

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
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final blocks = _parseContentBlocks(rawContent);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: blocks.map((block) {
        return switch (block.type) {
          _BlockType.heading => Padding(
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
          ),
          _BlockType.bullet => Padding(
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
          ),
          _BlockType.paragraph => Padding(
            padding: EdgeInsets.only(bottom: 12.h),
            child: SelectableText(
              block.text,
              style: textTheme.bodyMedium?.copyWith(
                color: cs.onSurface,
                fontSize: 14.sp,
                height: 1.9,
              ),
            ),
          ),
        };
      }).toList(),
    );
  }
}

enum _BlockType { heading, bullet, paragraph }

class _ArticleBlock {
  final _BlockType type;
  final String text;

  const _ArticleBlock({required this.type, required this.text});
}
