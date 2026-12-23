import 'package:lurp/src/core/config.dart';
import 'package:lurp/src/domain/entities/posts/post_type.dart';
import 'package:lurp/src/domain/entities/entities.dart';

/// Represents a post within the Lurp system, which can be of various types (e.g. thought, selection, slider, rating, ranking).
class LurpPost {
  /// Creates a new [LurpPost] instance.
  LurpPost({
    required this.id,
    this.slug,
    required this.type,
    required this.state,
    required this.createdAt,
    required this.commentCount,
    required this.upvoteCount,
    required this.downvoteCount,
    required this.creator,
    required this.topComments,
    required this.media,
    required this.siuRating,
    PostContent? content,
    SelectionPoll? selection,
    ThoughtPost? thought,
    SliderPoll? slider,
    RatingPoll? rating,
    RankingPoll? ranking,
  }) : content = content ??
            thought ??
            selection ??
            slider ??
            rating ??
            ranking ??
            EmptyContent();

  /// Factory constructor to create an empty [LurpPost] template with optional overrides.
  factory LurpPost.fromEmpty({
    String? id,
    String? slug,
    String? type,
    String? state,
    DateTime? createdAt,
    int? commentCount,
    int? upvoteCount,
    int? downvoteCount,
    LurpUser? creator,
    List<LurpComment>? topComments,
    List<MediaEntity>? media,
    String? viewCommentsText,
    SelectionPoll? poll,
    ThoughtPost? thought,
    SliderPoll? slider,
  }) {
    return LurpPost(
      id: id ?? '',
      slug: slug,
      type: type ?? '',
      state: state ?? '',
      createdAt: createdAt ?? DateTime.now(),
      commentCount: commentCount ?? 0,
      upvoteCount: upvoteCount ?? 0,
      downvoteCount: downvoteCount ?? 0,
      creator: creator ?? LurpUser.unknown(),
      topComments: topComments ?? [],
      media: media ?? [],
      siuRating: '',
      selection: poll,
      thought: thought,
      slider: slider,
    );
  }

  /// The unique identifier of the post.
  final String id;

  /// The URL-friendly slug of the post, if available.
  final String? slug;

  /// The type of post (e.g. "thought", "selection", etc.).
  final String type;

  /// The state of the post (e.g. active, deleted, flagged).
  final String state;

  /// The timestamp when the post was created.
  final DateTime createdAt;

  /// The user who created the post.
  final LurpUser creator;

  /// The list of top comments associated with this post.
  final List<LurpComment>? topComments;

  /// The media attachments (images, videos, etc.) in this post.
  final List<MediaEntity> media;

  /// The total count of comments on this post.
  int commentCount;

  /// The total count of upvotes on this post.
  int upvoteCount;

  /// The total count of downvotes on this post.
  int downvoteCount;

  /// The rating action of the currently signed-in user (SIU) on this post.
  String siuRating;

  /// The customized button text for viewing comments.
  String? viewCommentsText;

  /// The post content payload (thought or poll).
  final PostContent content;

  /// Legacy getter for the thought content if this post contains a thought.
  ThoughtPost? get thought => content is ThoughtPost ? content as ThoughtPost : null;

  /// Legacy getter for the selection poll if this post contains a selection poll.
  SelectionPoll? get selection => content is SelectionPoll ? content as SelectionPoll : null;

  /// Legacy getter for the slider poll if this post contains a slider poll.
  SliderPoll? get slider => content is SliderPoll ? content as SliderPoll : null;

  /// Legacy getter for the rating poll if this post contains a rating poll.
  RatingPoll? get rating => content is RatingPoll ? content as RatingPoll : null;

  /// Legacy getter for the ranking poll if this post contains a ranking poll.
  RankingPoll? get ranking => content is RankingPoll ? content as RankingPoll : null;

  /// The relative URL route path for the post.
  String get path => '/p/${slug ?? id}';

  /// The absolute URL for the post.
  String get fullUrl => '${LurpConfig.baseUrl}/p/${slug ?? id}';

  /// Returns true if this is a plain text/thought post.
  bool get isThought => content is ThoughtPost;

  /// Returns true if this post contains a poll (selection, slider, rating, or ranking).
  bool get isPoll => content is Poll;

  /// Returns true if this is a selection/options poll.
  bool get isSelection => content is SelectionPoll;

  /// Returns true if this is a slider poll.
  bool get isSlider => content is SliderPoll;

  /// Returns true if this is a rating poll.
  bool get isRating => content is RatingPoll;

  /// Returns true if this is a ranking poll.
  bool get isRanking => content is RankingPoll;

  /// Returns a list of all content type models in this post.
  List<Object?> get allContentTypes => [
    thought,
    selection,
    slider,
    rating,
    ranking,
  ];

  /// Returns a list of all poll content type models in this post.
  List<Object?> get allPollContent => [selection, slider, rating, ranking];

  /// Returns true if the post has any valid content.
  bool get hasContent => content is! EmptyContent;

  /// The title of the post (retrieved from selection, slider, or rating sub-elements).
  String? get title {
    final postContent = content;
    if (postContent is Poll) {
      return postContent.title;
    }
    return null;
  }

  /// Casts a vote on the active poll type.
  void addVote(PollOption? option, double? value) {
    switch (content) {
      case SelectionPoll selection:
        selection.addVote(option);
      case SliderPoll slider:
        slider.addVote(value ?? 0);
      case RatingPoll rating:
        rating.addVote(value?.toInt() ?? 0);
      case RankingPoll ranking:
        ranking.addVote();
      default:
        break;
    }
  }

  /// Removes a vote from the active poll type.
  void removeVote() {
    final postContent = content;
    if (postContent is Poll) {
      postContent.removeVote();
    }
  }

  /// String constant matching the type name for a thought post.
  static final String thoughtType = PostType.thought.name;

  /// String constant matching the type name for an option/selection poll.
  static final String optionType = PostType.selection.name;

  /// String constant matching the type name for a slider poll.
  static final String sliderType = PostType.slider.name;

  /// String constant matching the type name for a rating poll.
  static final String ratingType = PostType.rating.name;

  /// String constant matching the type name for a ranking poll.
  static final String rankingType = PostType.ranking.name;
}
