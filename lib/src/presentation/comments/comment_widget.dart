import 'package:material_ui/material_ui.dart';
import 'package:lurp/src/core/utils/date_utils.dart';
import 'package:lurp/src/domain/entities/lurp_comment.dart';
import 'package:lurp/src/domain/entities/lurp_post.dart';

class CommentWidget extends StatelessWidget {
  const CommentWidget({super.key, required this.post, required this.comment});
  final LurpPost post;
  final LurpComment comment;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // top bar
          Container(
            margin: const EdgeInsets.only(left: 11, right: 12),
            padding: const EdgeInsets.fromLTRB(12, 5, 10, 7),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(50),
            ),
            child: Text.rich(
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              TextSpan(
                children: [
                  // username
                  TextSpan(
                    text: comment.creator.username,
                    style: textTheme.bodySmall!.copyWith(
                      fontWeight: FontWeight.w600,
                      color: comment.createdBySiu
                          ? colorScheme.primary
                          : colorScheme.onSurfaceVariant,
                    ),
                  ),
                  // time posted
                  TextSpan(
                    text: ', ${DateFormat.dateToWords(comment.createdAt)}',
                    style: textTheme.bodySmall!.copyWith(
                      color: colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 6),

          // main content
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: RichText(
              text: TextSpan(
                style: textTheme.bodyMedium!.copyWith(
                  color: colorScheme.onSurface.withValues(alpha: 0.8),
                ),
                children: [
                  if (comment.replyToUsername != null)
                    WidgetSpan(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        margin: const EdgeInsets.only(right: 5),
                        decoration: BoxDecoration(
                          color: colorScheme.secondary,
                          borderRadius: BorderRadius.circular(50),
                        ),
                        child: Text(
                          '@${comment.replyToUsername}',
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSecondary,
                          ),
                        ),
                      ),
                    ),
                  TextSpan(text: comment.text),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
