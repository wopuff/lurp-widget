import 'package:lurp/src/domain/entities/entities.dart';

/// Represents a post rendered by [Lurp] or [Lurp.local].
///
/// Provide one of [selection], [slider], [rating], or [thought] as the post
/// content, along with optional [creator] and [createdAt] metadata.
class LurpPost {
  /// Creates a new [LurpPost] instance.
  LurpPost({
    SelectionPoll? selection,
    SliderPoll? slider,
    RatingPoll? rating,
    ThoughtPost? thought,
    this.creator,
    this.createdAt,
  }) : content = thought ?? selection ?? slider ?? rating ?? EmptyContent();

  /// The username of the post creator, if any.
  final String? creator;

  /// The timestamp when the post was created, if any.
  final DateTime? createdAt;

  /// The post content payload (thought or poll).
  final PostContent content;

  /// The thought content if this post contains a thought.
  ThoughtPost? get thought =>
      content is ThoughtPost ? content as ThoughtPost : null;

  /// The selection poll if this post contains a selection poll.
  SelectionPoll? get selection =>
      content is SelectionPoll ? content as SelectionPoll : null;

  /// The slider poll if this post contains a slider poll.
  SliderPoll? get slider =>
      content is SliderPoll ? content as SliderPoll : null;

  /// The rating poll if this post contains a rating poll.
  RatingPoll? get rating =>
      content is RatingPoll ? content as RatingPoll : null;

  /// The ranking poll if this post contains a ranking poll.
  RankingPoll? get ranking =>
      content is RankingPoll ? content as RankingPoll : null;

  /// The relative URL route path for this post on Lurp, or `null` for local posts.
  String? get path => null;

  /// The absolute URL for this post on Lurp, or `null` for local posts.
  String? get fullUrl => null;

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

  /// Returns true if the post has any valid content.
  bool get hasContent => content is! EmptyContent;

  /// The title of the post (retrieved from selection, slider, or rating polls).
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
}
