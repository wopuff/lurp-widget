/// Base class representing any type of content payload inside a post (e.g. thoughts, polls).
abstract class PostContent {}

/// Represents an empty post content placeholder.
class EmptyContent extends PostContent {}

/// Interface representing any type of interactive poll.
abstract interface class Poll extends PostContent {
  /// The title or question of the poll.
  String get title;

  /// The total number of votes cast.
  int get voteCount;

  /// Returns true if the currently signed-in user has voted.
  bool get hasVoted;

  /// Removes the currently signed-in user's vote.
  void removeVote();
}
