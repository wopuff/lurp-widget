import 'package:lurp/src/domain/entities/posts/post_content.dart';

/// Represents a slider-based poll where users can vote by choosing a value along a range.
///
/// By default ([valueStart] = `0`, [valueEnd] = `1`), [averageValue], [votes],
/// and [userVote] are normalized between `0.0` and `1.0` and formatted on a
/// `0`–`10` scale. When a custom [valueStart] or [valueEnd] is provided, values
/// are expected directly in the `[valueStart, valueEnd]` range and formatted as-is.
class SliderPoll implements Poll {
  /// Creates a new [SliderPoll] instance.
  SliderPoll({
    required this.title,
    required this.averageValue,
    required this.voteCount,
    this.userVote,
    this.votes = const [],
    this.valueStart,
    this.valueEnd,
    this.valueSegments,
  }) {
    _updateStats();
  }

  /// The title or question of the slider poll.
  @override
  final String title;

  /// The list of individual votes plotted as markers along the slider.
  List<double> votes;

  /// The running average value of all cast votes.
  double averageValue;

  /// The total number of votes cast.
  @override
  int voteCount;

  @override
  bool get hasVoted => userVote != null;

  /// The vote value chosen by the user, if any.
  double? userVote;

  /// The starting value of the slider range (defaults to `0`).
  double? valueStart;

  /// The ending value of the slider range (defaults to `1`).
  double? valueEnd;

  /// The number of discrete segments the slider range is divided into.
  int? valueSegments;

  bool get _isDefaultUnitRange =>
      (valueStart ?? 0) == 0 && (valueEnd ?? 1) == 1;

  /// The formatted representation of the user's vote.
  String get formattedVote {
    if (userVote == null) return '0';
    final display = _isDefaultUnitRange ? userVote! * 10 : userVote!;
    return display.toStringAsFixed(1);
  }

  /// The formatted representation of the average vote score.
  String get formattedAverage {
    final display = _isDefaultUnitRange ? averageValue * 10 : averageValue;
    return display.toStringAsFixed(1);
  }

  /// Casts a new vote in the poll with [newValue].
  void addVote(double newValue) {
    if (userVote != null) return;

    if (voteCount <= 0) {
      averageValue = newValue;
      voteCount = 1;
      userVote = newValue;
      return;
    }

    averageValue = (averageValue * voteCount + newValue) / (voteCount + 1);

    voteCount++;
    userVote = newValue;
  }

  /// Removes the user's vote from the poll.
  @override
  void removeVote() {
    if (userVote == null) return;

    if (voteCount <= 1) {
      averageValue = 0;
      voteCount = 0;
      userVote = null;
      return;
    }

    averageValue = (averageValue * voteCount - userVote!) / (voteCount - 1);

    voteCount--;
    userVote = null;
  }

  /// Updates internal stats by deduplicating and cleaning up the vote list.
  void _updateStats() {
    final uniqueVotes = votes.toSet();
    if (userVote != null) {
      uniqueVotes.remove(userVote);
    }
    votes = uniqueVotes.toList();
  }
}
