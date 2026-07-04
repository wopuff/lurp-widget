import 'package:flutter/material.dart';
import 'package:lurp/src/domain/entities/entities.dart';
import 'package:lurp/src/presentation/posts/selection/poll_options.dart';
import 'package:lurp/src/presentation/posts/selection/selection_stats.dart';
import 'package:lurp/src/presentation/posts/shared/animated_stats.dart';

class SelectionWidget extends StatelessWidget {
  const SelectionWidget({
    super.key,
    required this.post,
    required this.showResults,
    this.onVote,
  });
  final LurpPost post;
  final bool showResults;
  final void Function(PollOption option)? onVote;

  SelectionPoll get poll => post.selection!;
  List<PollOption> get options => post.selection!.options;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PollOptionsWidget(
          post: post,
          showResults: showResults,
          onVote: onVote,
        ),
        const SizedBox(height: 12),
        AnimatedStats(
          hasVoted: showResults,
          child: SelectionStats(post: post),
        ),
      ],
    );
  }
}
