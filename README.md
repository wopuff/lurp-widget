# Lurp Widget

[![pub package](https://img.shields.io/pub/v/lurp.svg)](https://pub.dev/packages/lurp)
[![pub points](https://img.shields.io/pub/points/lurp.svg)](https://pub.dev/packages/lurp)

A premium, lightweight Flutter widget to embed interactive stats for polls, posts and comments using custom data or fetching directly from the Lurp backend's vast collection.

---

## Features

- **Offline & Online Rendering**: Fetch posts automatically using the Lurp backend or feed your own `LurpPost` models manually.
- **Visual Poll Types**:
  - **Selection Poll**: Shows options with proportional bar graphs representing vote distributions.
  - **Slider Poll**: Represents ratings on a sliding scale with average results and standard deviation indicators.
  - **Rating Poll**: Renders star ratings with pixel-perfect custom clipped layout for fractional stars.
  - **Thought Post**: Render general text posts/thoughts and announcements.
- **Embedded Comments**: Integrated top comments preview and comments sheet with a direct "View more on Lurp" link.
- **Customizable Theming**: Inherits your app's typography and applies Lurp's built-in dark/light colors by default, with full color overrides via `LurpTheme`.

---

## Getting Started

Add `lurp` to your `pubspec.yaml`:

```yaml
dependencies:
  lurp: ^0.4.0
```

Then run:
```bash
flutter pub get
```

---

## Usage

### 1. Initialize Configuration

Call `Lurp.initialize` before launching your app (e.g., in `main()`). If you have a Lurp API key, you put it here when you initialize (it is optional):

```dart
import 'package:flutter/material.dart';
import 'package:lurp/lurp.dart';

void main() {
  // Setup Lurp package configurations.
  // If you have a Lurp API key, you put it here when you initialize:
  Lurp.initialize(
    apiKey: 'YOUR_LURP_API_KEY', // Optional
    theme: LurpTheme.dark, // Optional default theme (auto dark/light if omitted)
  );
  runApp(const MyApp());
}
```

### 2. High-Level Integration (Lurp)

To display a poll or post dynamically from the Lurp API, use the default `Lurp` constructor. It handles request states, loading animations, error fallbacks, and content fetching internally:

```dart
import 'package:flutter/material.dart';
import 'package:lurp/lurp.dart';

class PollDetailsPage extends StatelessWidget {
  final String postId;

  const PollDetailsPage({super.key, required this.postId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Poll Stats')),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Lurp(
            id: postId,
            theme: LurpTheme.dark.copyWith(primary: Colors.orange), // Optional
            onCreatorTap: (username) {
              // Custom navigation or action when the creator's username is tapped
              print('Tapped creator: $username');
            },
            onShareTap: (post) {
              // Custom share handler (e.g. copy link, trigger system share sheet)
              print('Sharing post: ${post.fullUrl}');
            },
          ),
        ),
      ),
    );
  }
}
```

### 3. Lower-Level Custom Rendering (Lurp.local)

If you are caching data locally or constructing mock/custom content, you can bypass the backend and pass a `LurpPost` model directly into `Lurp.local`:

```dart
import 'package:flutter/material.dart';
import 'package:lurp/lurp.dart';

Widget buildCustomMockPoll() {
  final mockPost = LurpPost(
    selection: SelectionPoll(
      title: 'What is your favorite Flutter state management solution?',
      options: [
        PollOption(text: 'Bloc', voteCount: 450),
        PollOption(text: 'Riverpod', voteCount: 510),
        PollOption(text: 'Provider', voteCount: 220),
      ],
    ),
  );

  return Lurp.local(
    post: mockPost,
    onShareTap: (post) => print('Share clicked'),
  );
}
```

---

## Previewing and Testing

An interactive demo showing all poll styles (Selection, Slider, Rating, and Thought) is available in the [example](example) directory.

To run it on Web:
```bash
cd example
flutter run -d chrome
```

To run it on Windows:
```bash
cd example
flutter run -d windows
```

---

## Additional Information

- **Filing Issues**: Report bugs or feature requests on the [GitHub Issue Tracker](https://github.com/wopuff/lurp-widget/issues).
- **Contributing**: Contributions are welcome! Feel free to open a Pull Request.
- **License**: Released under the [BSD 3-Clause License](LICENSE).
