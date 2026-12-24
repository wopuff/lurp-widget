import 'package:lurp/src/core/config.dart';
import 'package:lurp/src/domain/entities/entities.dart';

/// Internal [LurpPost] subclass for posts fetched from the Lurp API.
///
/// Holds backend-specific metadata (`id`, `slug`, `commentCount`, `media`) so
/// those parameters stay hidden from the public [LurpPost] constructor.
class RemoteLurpPost extends LurpPost {
  RemoteLurpPost({
    required this.id,
    this.slug,
    required this.commentCount,
    this.media = const [],
    this.creatorFlatUsername,
    super.selection,
    super.slider,
    super.rating,
    super.thought,
    super.creator,
    super.createdAt,
  });

  /// The unique identifier of the post on Lurp.
  final String id;

  /// The URL-friendly slug of the post, if available.
  final String? slug;

  /// The total count of comments on this post.
  int commentCount;

  /// The media attachments (images, videos, etc.) in this post.
  final List<LurpMedia> media;

  /// The lowercased/flat username of the creator for profile URLs.
  final String? creatorFlatUsername;

  /// The profile URL of the creator on Lurp, if available.
  String? get creatorUrl => creator != null
      ? '${LurpConfig.baseUrl}/u/${creatorFlatUsername ?? creator}'
      : null;

  @override
  String get path => '/p/${slug ?? id}';

  @override
  String get fullUrl => '${LurpConfig.baseUrl}/p/${slug ?? id}';
}
