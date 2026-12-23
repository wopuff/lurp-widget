import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:lurp/src/core/assets.dart';
import 'package:lurp/src/presentation/posts/shared/infobar_button.dart';

class PostInfoBar extends StatelessWidget {
  const PostInfoBar({super.key, this.onMenuTap});
  final void Function(BuildContext buttonContext)? onMenuTap;

  static const double height = 30;
  static const double spacing = 4;
  static const double connectedSpacing = 2.5;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Builder(
              builder: (buttonContext) => PostInfoBarButton(
                iconAsset: Assets.menu,
                iconSize: 15.5,
                iconRotation: math.pi / 2,
                action: onMenuTap != null
                    ? () => onMenuTap!(buttonContext)
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
