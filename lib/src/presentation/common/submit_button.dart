import 'package:material_ui/material_ui.dart';
import 'package:lurp/src/core/assets.dart';
import 'package:lurp/src/presentation/common/icon_asset.dart';

class SubmitButton extends StatelessWidget {
  const SubmitButton({super.key, this.action, this.size});
  final VoidCallback? action;
  final Size? size;

  @override
  Widget build(BuildContext context) {
    return SizedBox.fromSize(
      size: size ?? const Size.fromHeight(50),
      child: ElevatedButton(
        onPressed: action,
        style: ElevatedButton.styleFrom(
          backgroundColor: Theme.of(context).colorScheme.primary,
          surfaceTintColor: Theme.of(context).colorScheme.primary,
          foregroundColor: Theme.of(context).colorScheme.onPrimary,
          padding: EdgeInsets.zero,
          alignment: Alignment.center,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.5),
          ),
        ),
        child: IconAsset(
          Assets.arrowUp,
          color: Theme.of(context).colorScheme.onPrimary,
          size: 25,
        ),
      ),
    );
  }
}
