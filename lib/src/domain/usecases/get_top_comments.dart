import 'package:lurp/src/core/logger.dart';
import 'package:lurp/src/domain/repositories/lurp_comment_repository.dart';
import 'package:lurp/src/domain/entities/entities.dart';

class GetTopComments {
  GetTopComments({required this.repository});
  final LurpCommentRepository repository;

  Future<List<LurpComment>> call(LurpPost post) async {
    if (post.id.isEmpty) return [];

    try {
      int minLikeCount = 1;
      int maxCommentCount = 3;
      final comments = await repository.getTopComments(
        post.id,
        minLikeCount,
        maxCommentCount,
      );

      // Filter out null comments and comments with unknown users
      return comments
          .whereType<LurpComment>()
          .where((comment) => !comment.creator.isUnknown())
          .toList();
    } catch (e) {
      logger.e('GetTopComments: $e');
      return [];
    }
  }
}
