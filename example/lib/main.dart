import 'package:material_ui/material_ui.dart';
import 'package:lurp/lurp.dart';
import 'home_page.dart';

void main() {
  // Initialize Lurp configurations
  Lurp.initialize(apiKey: 'example-api-key');
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lurp Widget Example',
      theme: ThemeData.dark(useMaterial3: true).copyWith(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFA24AEB),
          brightness: Brightness.dark,
        ),
      ),
      home: const ExampleHomeScreen(initialPostId: 'eLXplNKyfrb'),
    );
  }
}
