import 'package:lurp/src/domain/entities/posts/post_content.dart';

/// Represents a single option in a selection poll.
class PollOption {
  /// Creates a new [PollOption] instance.
  ///
  /// If [key] is omitted, it defaults to [text].
  PollOption({
    String? key,
    required this.text,
    required this.voteCount,
  }) : key = key ?? text;

  /// The unique key identifying this option.
  final String key;

  /// The human-readable text display for this option.
  final String text;

  /// The total number of votes this option has received.
  int voteCount;

  /// The proportion of total votes cast in the poll that went to this option (0.0 to 1.0).
  double voteProportion = 0;

  /// The index of the color assigned to this option for statistics rendering.
  int colorIndex = 0;

  /// Increments the vote count of this option.
  void incrementVoteCount() => voteCount++;

  /// Decrements the vote count of this option.
  void decrementVoteCount() => voteCount--;
}

/// Represents a multiple-choice selection poll.
class SelectionPoll implements Poll {
  /// Creates a new [SelectionPoll] instance.
  ///
  /// If [voteCount] is omitted, it is summed automatically from [options].
  SelectionPoll({
    required this.title,
    required this.options,
    this.userVote,
    int? voteCount,
  }) : voteCount =
           voteCount ??
           options.fold(0, (sum, option) => sum + option.voteCount) {
    _updateStats(shuffleOptions: true);
  }

  /// The title or question of the selection poll.
  @override
  final String title;

  /// The list of options available in this poll.
  final List<PollOption> options;

  /// The key of the option chosen by the user, if any.
  String? userVote;

  /// The total count of votes cast in this poll.
  @override
  int voteCount;

  @override
  bool get hasVoted => userVote != null && userVote!.isNotEmpty;

  /// The total number of options in the poll.
  int get optionCount => options.length;

  /// Voted option groups, grouped by vote count (highest to lowest).
  List<List<PollOption>> votedOptionGroups = <List<PollOption>>[];

  /// Casts a vote on [voteOption].
  void addVote(PollOption? voteOption) {
    if (voteOption == null || userVote != null) return;

    for (var option in options) {
      if (option.key == voteOption.key) {
        option.incrementVoteCount();
        break;
      }
    }

    voteCount++;
    userVote = voteOption.key;

    _updateStats();
  }

  /// Removes the user's vote from the poll.
  @override
  void removeVote() {
    if (userVote == null || userVote!.isEmpty) return;

    for (var option in options) {
      if (option.key == userVote) {
        option.decrementVoteCount();
        break;
      }
    }

    voteCount--;
    userVote = null;

    _updateStats();
  }

  /// Updates internal statistics (proportions, color indexes, groupings, etc.).
  void _updateStats({bool shuffleOptions = false}) {
    // avoid updates if no votes exist
    if (voteCount == 0) return;

    // calculate proportions
    for (var option in options) {
      option.voteProportion = option.voteCount / voteCount;
    }

    // group options
    var groupedOptionsMap = <int, List<PollOption>>{};
    for (var option in options) {
      groupedOptionsMap
          .putIfAbsent(option.voteCount, () => <PollOption>[])
          .add(option);
    }
    var groupedOptions = groupedOptionsMap.values.toList();

    // shuffle options
    if (shuffleOptions) {
      groupedOptions.shuffle();
      options.clear();
      for (var group in groupedOptions) {
        group.shuffle();
        for (var option in group) {
          options.add(option);
        }
      }
    }

    // assign voted option groups
    votedOptionGroups = groupedOptions
        .where(
          (List<PollOption> group) =>
              group.isNotEmpty && group.first.voteCount > 0,
        )
        .toList();

    // sort option groups with highest vote count first
    groupedOptions.sort(
      (List<PollOption> a, List<PollOption> b) =>
          b.first.voteCount.compareTo(a.first.voteCount),
    );

    // create random color indexes, at least 4 different colors
    var colorIndexes = List<int>.generate(
      groupedOptions.length < 4 ? 3 : groupedOptions.length - 1,
      (int index) => index + 1,
    );
    colorIndexes.shuffle();
    colorIndexes.insert(0, 0); // most voted always gets index 0

    // options in each group get the same color index
    for (var i = 0; i < groupedOptions.length; i++) {
      for (var j = 0; j < groupedOptions[i].length; j++) {
        groupedOptions[i][j].colorIndex = colorIndexes[i];
      }
    }
  }
}
