import 'package:material_ui/material_ui.dart';
import 'package:lurp/lurp.dart';

class PostPage extends StatelessWidget {
  const PostPage({
    super.key,
    required this.postId,
    required this.onThemeModeChanged,
  });

  final String postId;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final lurpTheme = isDark ? LurpTheme.dark : LurpTheme.light;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        titleSpacing: 0,
        centerTitle: true,
        title: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: SizedBox(
            width: double.infinity,
            child: Padding(
              padding: const EdgeInsets.only(left: 4.0, right: 2.0),
              child: Row(
                children: [
                  const BackButton(),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      'Post: $postId',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    tooltip: isDark
                        ? 'Switch to light mode'
                        : 'Switch to dark mode',
                    icon: Icon(isDark ? Icons.dark_mode : Icons.light_mode),
                    onPressed: () => onThemeModeChanged(
                      isDark ? ThemeMode.light : ThemeMode.dark,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: LayoutBuilder(
        builder: (context, viewportConstraints) {
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: viewportConstraints.maxHeight,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16.0),
                    child: Lurp(
                      postId: postId,
                      theme: lurpTheme,
                      onVote: (_) {},
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
