import 'package:material_ui/material_ui.dart';
import 'package:lurp/src/core/utils/string_utils.dart';
import 'package:lurp/src/domain/entities/entities.dart';
import 'package:lurp/src/presentation/posts/slider/slider_markers.dart';
import 'package:lurp/src/presentation/posts/shared/animated_stats.dart';

class SliderWidget extends StatefulWidget {
  const SliderWidget({
    super.key,
    required this.post,
    required this.showResults,
    this.onVote,
  });
  final LurpPost post;
  final bool showResults;
  final void Function(double value)? onVote;

  @override
  State<SliderWidget> createState() => _SliderWidgetState();
}

class _SliderWidgetState extends State<SliderWidget> {
  double? _draggingValue;

  SliderPoll get slider => widget.post.slider!;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final minVal = slider.valueStart ?? 0;
    final maxVal = slider.valueEnd ?? 1;
    final hasDeviatingRange = minVal != 0 || maxVal != 1;
    final showMarkersOrLabels = widget.showResults || hasDeviatingRange;
    final hasUserVote = slider.userVote != null;

    final displayValue = widget.showResults
        ? (slider.userVote ?? slider.averageValue)
        : (_draggingValue ?? minVal);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          spacing: 6,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: SizedBox(
                height: 30,
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.centerLeft,
                  children: [
                    SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        trackHeight: 30,
                        tickMarkShape: widget.showResults
                            ? SliderTickMarkShape.noTickMark
                            : null,
                        disabledThumbColor: colorScheme.onPrimary,
                        disabledActiveTrackColor: hasUserVote
                            ? colorScheme.secondary
                            : colorScheme.primary,
                        disabledInactiveTrackColor: colorScheme.secondary,
                      ),
                      child: Slider(
                        value: displayValue.clamp(minVal, maxVal),
                        min: minVal,
                        max: maxVal,
                        divisions:
                            !widget.showResults &&
                                slider.valueSegments != null &&
                                slider.valueSegments! > 0
                            ? slider.valueSegments
                            : null,
                        padding: EdgeInsets.zero,
                        thumbColor: colorScheme.onPrimary,
                        activeColor: widget.showResults
                            ? colorScheme.secondary
                            : colorScheme.primary,
                        inactiveColor: colorScheme.secondary,
                        onChanged: widget.showResults
                            ? null
                            : (val) {
                                setState(() {
                                  _draggingValue = val;
                                });
                              },
                        onChangeEnd: widget.showResults
                            ? null
                            : (val) {
                                widget.onVote?.call(val);
                              },
                      ),
                    ),
                    if (showMarkersOrLabels)
                      Positioned.fill(
                        child: SliderMarkers(
                          votes: slider.votes,
                          userVote: slider.userVote,
                          average: slider.averageValue,
                          valueStart: minVal,
                          valueEnd: maxVal,
                          showStats: widget.showResults,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: showMarkersOrLabels ? 25 : 0),
        AnimatedStats(
          hasVoted: widget.showResults,
          text:
              '${slider.voteCount} ${'vote'.plural(slider.voteCount)}, ${slider.formattedAverage} average',
        ),
      ],
    );
  }
}
