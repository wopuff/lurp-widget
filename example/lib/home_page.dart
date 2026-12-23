import 'package:material_ui/material_ui.dart';
import 'package:lurp/lurp.dart';
import 'live_post_page.dart';
import 'mock_posts.dart';

class ExampleHomeScreen extends StatefulWidget {
  const ExampleHomeScreen({
    super.key,
    this.initialPostId = '',
    required this.themeMode,
    required this.onThemeModeChanged,
  });

  final String initialPostId;
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  @override
  State<ExampleHomeScreen> createState() => _ExampleHomeScreenState();
}

class _ExampleHomeScreenState extends State<ExampleHomeScreen> {
  int _currentIndex = 0;
  late final TextEditingController _postIdController = TextEditingController(
    text: widget.initialPostId,
  );

  // List of mock posts to render directly using Lurp
  late final List<LurpPost> _mockPosts = createMockPosts();

  @override
  void dispose() {
    _postIdController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.themeMode == ThemeMode.dark;
    final lurpTheme = isDark ? LurpTheme.dark : LurpTheme.light;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        centerTitle: true,
        title: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: SizedBox(
            width: double.infinity,
            child: Padding(
              padding: const EdgeInsets.only(left: 10.0, right: 2.0),
              child: Row(
                children: [
                  const Expanded(child: Text('Lurp Example')),
                  IconButton(
                    tooltip: isDark
                        ? 'Switch to light mode'
                        : 'Switch to dark mode',
                    icon: Icon(isDark ? Icons.dark_mode : Icons.light_mode),
                    onPressed: () => widget.onThemeModeChanged(
                      isDark ? ThemeMode.light : ThemeMode.dark,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          // Tab buttons to toggle mock posts
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10.0, 4.0, 10.0, 12.0),
                child: SizedBox(
                  width: double.infinity,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      spacing: 8,
                      children: [
                        _buildTabButton(0, 'Selection'),
                        _buildTabButton(1, 'Slider'),
                        _buildTabButton(2, 'Rating'),
                        _buildTabButton(3, 'Thought'),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: LayoutBuilder(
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
                          padding: const EdgeInsets.only(
                            top: 8.0,
                            bottom: 24.0,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // Mock Widget Preview
                              _buildSectionTitle(context, 'Lurp.local(...)'),
                              const SizedBox(height: 10),
                              Lurp.local(
                                post: _mockPosts[_currentIndex],
                                theme: lurpTheme,
                                onCreatorTap: (creator) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Tapped creator: ${creator.username}',
                                      ),
                                    ),
                                  );
                                },
                                onShareTap: (post) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Sharing URL: ${post.fullUrl}',
                                      ),
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(height: 40),

                              // Live Widget Load section
                              _buildSectionTitle(context, 'Lurp(id: ...)'),
                              const SizedBox(height: 16),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10.0,
                                ),
                                child: LayoutBuilder(
                                  builder: (context, constraints) {
                                    final isNarrow = constraints.maxWidth < 400;
                                    final textField = TextField(
                                      controller: _postIdController,
                                      decoration: InputDecoration(
                                        labelText: 'Post ID',
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            8.0,
                                          ),
                                        ),
                                      ),
                                    );
                                    final loadButton = ElevatedButton.icon(
                                      style: ElevatedButton.styleFrom(
                                        elevation: 0,
                                        shadowColor: Colors.transparent,
                                        minimumSize: isNarrow
                                            ? const Size(0, 48)
                                            : null,
                                        backgroundColor: Theme.of(
                                          context,
                                        ).colorScheme.secondaryContainer,
                                        foregroundColor: Theme.of(
                                          context,
                                        ).colorScheme.onSecondaryContainer,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            8.0,
                                          ),
                                        ),
                                      ),
                                      icon: const Icon(Icons.download),
                                      label: const Text('Load'),
                                      onPressed: () {
                                        final id = _postIdController.text
                                            .trim();
                                        if (id.isEmpty) return;
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => LivePostPage(
                                              postId: id,
                                              theme: lurpTheme,
                                            ),
                                          ),
                                        );
                                      },
                                    );

                                    if (isNarrow) {
                                      return Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          textField,
                                          const SizedBox(height: 12),
                                          loadButton,
                                        ],
                                      );
                                    }

                                    return IntrinsicHeight(
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          Expanded(child: textField),
                                          const SizedBox(width: 12),
                                          loadButton,
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    final color = Theme.of(context).colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 3.0),
            child: Icon(Icons.code, size: 20, color: color),
          ),
          const SizedBox(width: 6),
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
              height: 1.0,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabButton(int index, String label) {
    final isSelected = _currentIndex == index;
    return ChoiceChip(
      showCheckmark: false,
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) {
          setState(() {
            _currentIndex = index;
          });
        }
      },
    );
  }
}
