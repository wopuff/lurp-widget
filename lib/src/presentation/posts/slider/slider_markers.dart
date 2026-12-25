import 'package:material_ui/material_ui.dart';
import 'package:lurp/src/core/assets.dart';
import 'package:lurp/src/core/theme/poll_colors.dart';
import 'package:lurp/src/presentation/common/icon_asset.dart';

class SliderMarkers extends StatelessWidget {
  const SliderMarkers({
    super.key,
    required this.votes,
    this.userVote,
    required this.average,
    this.valueStart = 0,
    this.valueEnd = 1,
    this.showStats = true,
  });

  final List<double> votes;
  final double? userVote;
  final double average;
  final double valueStart;
  final double valueEnd;
  final bool showStats;

  double _getFraction(double v) {
    final range = valueEnd - valueStart;
    if (range <= 0) return 0.0;
    return ((v - valueStart) / range).clamp(0.0, 1.0);
  }

  double xFor(double v, double trackWidth, {double thumbRadius = 15.0}) {
    final fraction = _getFraction(v);
    return (fraction * trackWidth).clamp(thumbRadius, trackWidth - thumbRadius);
  }

  String _formatBound(double value) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return value.toStringAsFixed(1);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final trackWidth = constraints.maxWidth;
        const arrowSize = 13.0;
        final avgFraction = _getFraction(average);
        final bool deviatesFromDefault = valueStart != 0 || valueEnd != 1;
        final labelStyle = Theme.of(context).textTheme.bodySmall?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
          fontSize: 13.5,
        );

        final otherVotes = List<double>.from(votes);
        if (userVote != null) {
          final idx = otherVotes.indexWhere(
            (v) => (v - userVote!).abs() < 0.0001,
          );
          if (idx != -1) {
            otherVotes.removeAt(idx);
          }
        }

        final arrowWidget = IconAsset(
          Assets.arrowUp,
          size: arrowSize,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        );

        final avgLabelWidget = Padding(
          padding: const EdgeInsets.only(top: 3.5),
          child: Text('AVG', style: labelStyle),
        );

        return Stack(
          clipBehavior: Clip.none,
          children: [
            // --- Individual votes (Circles) ---
            if (showStats)
              for (int i = 0; i < otherVotes.length; i++)
                Positioned(
                  left: xFor(otherVotes[i], trackWidth) - 7.5,
                  top: 0,
                  bottom: 0,
                  child: IgnorePointer(
                    child: Align(
                      alignment: Alignment.center,
                      child: Container(
                        width: 15,
                        height: 15,
                        decoration: BoxDecoration(
                          color: PollColors
                              .lightList[(i + 1) % PollColors.lightList.length],
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Theme.of(context).colorScheme.onPrimary,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

            // --- Start value (farthest left) ---
            if (deviatesFromDefault)
              Positioned(
                left: 0,
                top: 35,
                child: IgnorePointer(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 3.5),
                    child: Text(_formatBound(valueStart), style: labelStyle),
                  ),
                ),
              ),

            // --- End value (farthest right) ---
            if (deviatesFromDefault)
              Positioned(
                right: 0,
                top: 35,
                child: IgnorePointer(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 3.5),
                    child: Text(_formatBound(valueEnd), style: labelStyle),
                  ),
                ),
              ),

            // --- Average marker (Arrow pointing up) ---
            if (showStats)
              Positioned(
                left: avgFraction <= 0.5
                    ? xFor(average, trackWidth) - (arrowSize / 2)
                    : null,
                right: avgFraction > 0.5
                    ? trackWidth - xFor(average, trackWidth) - (arrowSize / 2)
                    : null,
                top: 35,
                child: IgnorePointer(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (avgFraction > 0.5) ...[
                        avgLabelWidget,
                        const SizedBox(width: 6),
                      ],
                      arrowWidget,
                      if (avgFraction <= 0.5) ...[
                        const SizedBox(width: 6),
                        avgLabelWidget,
                      ],
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
