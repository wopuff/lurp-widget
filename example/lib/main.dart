import 'package:material_ui/material_ui.dart';
import 'package:lurp/lurp.dart';
import 'home_page.dart';

void main() {
  // Initialize Lurp configurations
  Lurp.initialize(apiKey: 'example-api-key');
  runApp(const Example(initialId: 'eLXplNKyfrb'));
}

class Example extends StatefulWidget {
  const Example({super.key, this.initialId = ''});

  final String initialId;

  @override
  State<Example> createState() => _ExampleState();
}

class _ExampleState extends State<Example> {
  ThemeMode _themeMode = ThemeMode.dark;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Lurp Example',
      themeMode: _themeMode,
      theme: ThemeData.light(useMaterial3: true).copyWith(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6200EE),
          brightness: Brightness.light,
        ),
      ),
      darkTheme: ThemeData.dark(useMaterial3: true).copyWith(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6200EE),
          brightness: Brightness.dark,
        ),
      ),
      home: ExampleHomeScreen(
        initialPostId: widget.initialId,
        themeMode: _themeMode,
        onThemeModeChanged: (mode) {
          setState(() {
            _themeMode = mode;
          });
        },
      ),
    );
  }
}
