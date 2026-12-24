import 'package:lurp/src/core/api/api_client.dart';
import 'package:lurp/src/core/logger.dart';
import 'package:lurp/src/data/models/lurp_comment_model.dart';
import 'package:lurp/src/data/models/lurp_post_model.dart';
import 'package:lurp/src/domain/entities/entities.dart';

class LurpApiService {
  const LurpApiService();

  static const int _initialCommentLimit = 7;
  static const int _paginationCommentLimit = 8;

  Future<RemoteLurpPost?> getPost(String postId) async {
    try {
      final result = await ApiClient.get('posts/slug/$postId');
      final data = result.data;

      if (data['success'] == true) {
        return LurpPostModel.fromData(data['post']).toEntity();
      } else {
        logger.e('Error getting post: ${data['message']}');
      }
    } catch (e) {
      logger.e('Error getting post: $e');
    }

    return null;
  }

  Future<List<LurpComment>> getTopComments(RemoteLurpPost post) async {
    if (post.id.isEmpty) return [];

    try {
      final response = await ApiClient.get('comments/top/${post.id}');
      final data = response.data;
      final commentsData = data['comments'] as List<dynamic>? ?? [];

      return commentsData
          .map((p) => LurpCommentModel.fromData(p).toEntity())
          .where((comment) => !comment.creator.isUnknown)
          .toList();
    } catch (e, st) {
      logger.e('getTopComments failed', error: e, stackTrace: st);
      return [];
    }
  }

  Future<CommentsFeed> getCommentsFeed(
    RemoteLurpPost post, {
    String? cursor,
  }) async {
    if (post.commentCount == 0) {
      return CommentsFeed.empty();
    }

    final queryParams = <String, String>{
      'limit': cursor == null
          ? '$_initialCommentLimit'
          : '$_paginationCommentLimit',
      'cursor': ?cursor,
    };

    try {
      final response = await ApiClient.get(
        'comments/feed/${post.id}',
        queryParams,
      );
      final data = response.data;
      final newCursor = data['nextCursor'] as String?;
      final commentsData = data['comments'] as List<dynamic>? ?? [];

      final cleanedComments = commentsData
          .map((p) => LurpCommentModel.fromData(p).toEntity())
          .where((c) => !c.creator.isUnknown)
          .toList();

      return CommentsFeed(
        comments: cleanedComments,
        hasMore: commentsData.isNotEmpty && newCursor != null,
        cursor: newCursor,
      );
    } catch (e, st) {
      logger.e('getCommentsFeed failed', error: e, stackTrace: st);
      return CommentsFeed(comments: [], hasMore: false, cursor: cursor);
    }
  }
}
