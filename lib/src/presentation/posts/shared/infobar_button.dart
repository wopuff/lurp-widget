import 'package:material_ui/material_ui.dart';
import 'package:lurp/src/core/assets.dart';
import 'package:lurp/src/core/utils/color_utils.dart';
import 'package:lurp/src/presentation/common/icon_asset.dart';

class PostInfoBarButton extends StatelessWidget {
  const PostInfoBarButton({
    super.key,
    this.child,
    this.action,
    this.isActive = false,
    this.roundedLeft = true,
    this.roundedRight = true,
    this.spacingRight = false,
    this.connectedSpacing = false,
    this.minWidth,
    this.padding,
    this.iconAsset,
    this.iconSize = 14,
    this.iconRotation = 0,
  });
  final Widget? child;
  final String? iconAsset;
  final VoidCallback? action;
  final bool isActive;

  final bool roundedLeft;
  final bool roundedRight;

  final bool spacingRight;
  final bool connectedSpacing;

  final double? minWidth;
  final EdgeInsets? padding;
  final double iconSize;
  final double iconRotation;

  static const double _height = 30;
  static const double _radius = 10;
  static const double _smallRadius = 3.5;
  static const double _minWidth = 40;
  static const double _spacing = 4;
  static const double _connectedSpacing = 2.5;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        right: spacingRight
            ? (connectedSpacing ? _connectedSpacing : _spacing)
            : 0,
      ),
      child: ElevatedButton(
        onPressed: action,
        style: ElevatedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.horizontal(
              left: Radius.circular(roundedLeft ? _radius : _smallRadius),
              right: Radius.circular(roundedRight ? _radius : _smallRadius),
            ),
            side: BorderSide.none,
          ),
          backgroundColor: isActive
              ? Theme.of(context).colorScheme.onSurface.withAlpha(65)
              : Theme.of(context).colorScheme.surface,
          disabledBackgroundColor: Theme.of(context).colorScheme.surface,
          surfaceTintColor: Theme.of(context).scaffoldBackgroundColor,
          padding: padding ?? EdgeInsets.zero,
          minimumSize: Size(minWidth ?? _minWidth, _height + 10),
        ),
        child:
            child ??
            Transform.rotate(
              angle: iconRotation,
              child: IconAsset(
                iconAsset ?? Assets.share,
                color: Theme.of(context).colorScheme.onSurface.dim(0.5),
                size: iconSize,
              ),
            ),
      ),
    );
  }
}
