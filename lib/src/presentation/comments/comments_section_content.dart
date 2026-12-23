import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:lurp/src/presentation/common/divider.dart';
import 'package:lurp/src/presentation/common/progress_indicator.dart';
import 'package:lurp/src/domain/entities/lurp_comment.dart';
import 'package:lurp/src/domain/usecases/get_comment_feed.dart';
import 'package:lurp/src/data/repositories/lurp_comment_repository_impl.dart';
import 'package:lurp/src/presentation/comments/comment_widget.dart';
import 'package:lurp/src/domain/entities/lurp_post.dart';

class CommentsSectionContent extends StatefulWidget {
  const CommentsSectionContent({super.key, required this.post});
  final LurpPost post;

  @override
  State<CommentsSectionContent> createState() => _CommentsSectionContentState();
}

class _CommentsSectionContentState extends State<CommentsSectionContent> {
  final List<LurpComment> _comments = [];
  bool _isLoading = false;
  bool _hasMore = false;
  late final GetCommentFeed _getCommentFeed;

  @override
  void initState() {
    super.initState();
    _getCommentFeed = GetCommentFeed(repository: LurpCommentRepositoryImpl());
    _loadComments();
  }

  Future<void> _loadComments() async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final feed = await _getCommentFeed.call(widget.post, null);
      if (!mounted) return;
      setState(() {
        _comments.addAll(feed.comments);
        _hasMore = feed.hasMore;
      });
    } catch (e) {
      // Log or handle error
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _openOnLurp() async {
    await launchUrl(
      Uri.parse(widget.post.fullUrl),
      mode: LaunchMode.externalApplication,
    );
  }

  Widget _buildOpenOnLurpButton(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final label = _hasMore ? 'View more on Lurp' : 'Comment on Lurp';

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: _openOnLurp,
          style: ElevatedButton.styleFrom(
            elevation: 0,
            shadowColor: Colors.transparent,
            backgroundColor: colorScheme.secondary,
            foregroundColor: colorScheme.onSecondary,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.5),
            ),
          ),
          icon: Icon(Icons.open_in_new, size: 18, color: colorScheme.onSecondary),
          label: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_comments.isEmpty && _isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 15),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [CustomProgressIndicator()],
        ),
      );
    }

    if (_comments.isEmpty) {
      return _buildOpenOnLurpButton(context);
    }

    final itemCount = _comments.length + 1;

    return ListView.separated(
      // ignore: deprecated_member_use
      cacheExtent: 50,
      shrinkWrap: true,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(top: 6),
      itemCount: itemCount,
      separatorBuilder: (context, i) => i < _comments.length - 1
          ? const CustomDivider()
          : const SizedBox.shrink(),
      itemBuilder: (context, i) {
        if (i == _comments.length) {
          return _buildOpenOnLurpButton(context);
        }

        return CommentWidget(post: widget.post, comment: _comments[i]);
      },
    );
  }
}
