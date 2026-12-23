import 'package:lurp/lurp.dart';

List<LurpPost> createMockPosts() {
  final mockCreator = LurpUser(
    uid: 'user-123',
    username: 'LurpDeveloper',
    flatUsername: 'lurpdeveloper',
    rank: 'Pro Creator',
  );

  return [
    // 1. Selection Poll
    LurpPost(
      id: 'poll-selection',
      type: 'selection',
      state: 'visible',
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      commentCount: 42,
      upvoteCount: 156,
      downvoteCount: 3,
      creator: mockCreator,
      topComments: [],
      media: [],
      siuRating: '',
      selection: SelectionPoll(
        title: 'What is your favorite Flutter state management solution?',
        options: [
          PollOption(key: 'bloc', text: 'Bloc / Cubit', voteCount: 450),
          PollOption(key: 'provider', text: 'Provider', voteCount: 220),
          PollOption(key: 'riverpod', text: 'Riverpod', voteCount: 510),
          PollOption(
            key: 'signals',
            text: 'Signals / GetX / MobX',
            voteCount: 95,
          ),
        ],
        siuVote: null,
        voteCount: 1275,
      ),
    ),

    // 2. Slider Poll
    LurpPost(
      id: 'poll-slider',
      type: 'slider',
      state: 'visible',
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      commentCount: 18,
      upvoteCount: 89,
      downvoteCount: 1,
      creator: mockCreator,
      topComments: [],
      media: [],
      siuRating: '',
      slider: SliderPoll(
        title: 'Rate the developer experience of Flutter 3.x (0 to 10):',
        siuVote: null,
        averageValue: 0.87, // 8.7 out of 10
        voteCount: 320,
        votes: [0.8, 0.9, 1.0, 0.8],
        valueStart: 0.0,
        valueEnd: 10.0,
        valueSegments: 10,
      ),
    ),

    // 3. Rating Poll
    LurpPost(
      id: 'poll-rating',
      type: 'rating',
      state: 'visible',
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
      commentCount: 9,
      upvoteCount: 47,
      downvoteCount: 0,
      creator: mockCreator,
      topComments: [],
      media: [],
      siuRating: '',
      rating: RatingPoll(
        title: 'How would you rate the performance of compiled Flutter apps?',
        siuVote: null,
        averageValue: 4.3,
        voteCount: 85,
        starCount: 5,
      ),
    ),

    // 4. Thought Post
    LurpPost(
      id: 'thought-post',
      type: 'thought',
      state: 'visible',
      createdAt: DateTime.now().subtract(const Duration(minutes: 45)),
      commentCount: 5,
      upvoteCount: 23,
      downvoteCount: 1,
      creator: mockCreator,
      topComments: [],
      media: [],
      siuRating: '',
      thought: ThoughtPost(
        text:
            'Flutter is extremely powerful for building beautiful desktop and web apps besides mobile. Creating custom packages like this simplifies building modular architectures for larger applications!',
      ),
    ),
  ];
}
