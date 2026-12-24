import 'package:lurp/lurp.dart';

List<LurpPost> createMockPosts() {
  const mockCreator = 'LurpDeveloper';

  return [
    // 1. Selection Poll
    LurpPost(
      creator: mockCreator,
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      selection: SelectionPoll(
        title: 'What is your favorite Flutter state management solution?',
        options: [
          PollOption(text: 'Bloc / Cubit', voteCount: 450),
          PollOption(text: 'Provider', voteCount: 220),
          PollOption(text: 'Riverpod', voteCount: 510),
          PollOption(text: 'Signals / GetX / MobX', voteCount: 95),
        ],
      ),
    ),

    // 2. Slider Poll
    LurpPost(
      creator: mockCreator,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      slider: SliderPoll(
        title: 'Rate the developer experience of Flutter 3.x (0 to 10):',
        averageValue: 0.87,
        voteCount: 320,
        votes: [0.8, 0.9, 1.0, 0.8],
        valueStart: 0.0,
        valueEnd: 10.0,
        valueSegments: 10,
      ),
    ),

    // 3. Rating Poll
    LurpPost(
      creator: mockCreator,
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
      rating: RatingPoll(
        title: 'How would you rate the performance of compiled Flutter apps?',
        averageValue: 4.3,
        voteCount: 85,
        starCount: 5,
      ),
    ),

    // 4. Thought Post
    LurpPost(
      creator: mockCreator,
      createdAt: DateTime.now().subtract(const Duration(minutes: 45)),
      thought: ThoughtPost(
        text:
            'Flutter is extremely powerful for building beautiful desktop and web apps besides mobile. Creating custom packages like this simplifies building modular architectures for larger applications!',
      ),
    ),
  ];
}
