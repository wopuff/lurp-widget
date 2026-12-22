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

    final displayValue = widget.showResults
        ? slider.averageValue
        : (_draggingValue ?? slider.averageValue);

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
                        thumbShape: widget.showResults
                            ? SliderComponentShape.noThumb
                            : const RoundSliderThumbShape(
                                enabledThumbRadius: 10,
                              ),
                        disabledActiveTrackColor: colorScheme.primary,
                        disabledInactiveTrackColor: colorScheme.secondary,
                      ),
                      child: Slider(
                        value: displayValue.clamp(0.0, 1.0),
                        min: 0,
                        max: 1,
                        activeColor: colorScheme.primary,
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
                    if (widget.showResults)
                      Positioned.fill(
                        child: SliderMarkers(
                          votes: slider.votes,
                          average: slider.averageValue,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 25),
        AnimatedStats(
          hasVoted: widget.showResults,
          text:
              '${slider.voteCount} ${'vote'.plural(slider.voteCount)}, ${slider.formattedAverage} average',
        ),
      ],
    );
  }
}
