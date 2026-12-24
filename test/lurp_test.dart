import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:lurp/lurp.dart';
import 'package:lurp/src/data/models/lurp_post_model.dart';

void main() {
  final creator = LurpUser(
    uid: 'user-1',
    username: 'tester',
    flatUsername: 'tester',
    rank: 'member',
  );

  LurpPost makeSelectionPost({String? slug}) => LurpPost(
    id: 'uuid-1234',
    slug: slug,
    type: 'selection',
    state: 'visible',
    createdAt: DateTime(2026, 1, 1),
    commentCount: 2,
    upvoteCount: 10,
    downvoteCount: 1,
    creator: creator,
    topComments: [],
    media: [],
    siuRating: '',
    selection: SelectionPoll(
      title: 'Best language?',
      options: [
        PollOption(key: 'dart', text: 'Dart', voteCount: 10),
        PollOption(key: 'rust', text: 'Rust', voteCount: 5),
      ],
      siuVote: null,
      voteCount: 15,
    ),
  );

  group('LurpPost & LurpPostModel', () {
    test('uses slug in path and fullUrl when present, falling back to id', () {
      final withSlug = makeSelectionPost(slug: 'my-slug');
      expect(withSlug.path, '/p/my-slug');
      expect(withSlug.fullUrl, '${Lurp.baseUrl}/p/my-slug');

      final withoutSlug = makeSelectionPost();
      expect(withoutSlug.path, '/p/uuid-1234');
      expect(withoutSlug.fullUrl, '${Lurp.baseUrl}/p/uuid-1234');
    });

    test('LurpPostModel.fromData parses slug and selection poll', () {
      final model = LurpPostModel.fromData({
        'id': '11111111-1111-1111-1111-111111111111',
        'slug': 'eLXplNKyfrb',
        'type': 'selection',
        'state': 'visible',
        'authorId': 'user-1',
        'authorUsername': 'alice',
        'authorFlatUsername': 'alice',
        'authorRank': 'member',
        'createdAt': '2026-01-01T12:00:00.000Z',
        'commentCount': 3,
        'likeCount': 7,
        'dislikeCount': 0,
        'voteCount': 12,
        'title': 'Favorite fruit?',
        'pollOptions': [
          {'id': 'a', 'text': 'Apple', 'voteCount': 8},
          {'id': 'b', 'text': 'Banana', 'voteCount': 4},
        ],
      });

      final entity = model.toEntity();
      expect(entity.id, '11111111-1111-1111-1111-111111111111');
      expect(entity.slug, 'eLXplNKyfrb');
      expect(entity.fullUrl, '${Lurp.baseUrl}/p/eLXplNKyfrb');
      expect(entity.isSelection, isTrue);
      expect(entity.selection?.options.length, 2);
      expect(entity.creator.username, 'alice');
    });
  });

  group('LurpTheme', () {
    test('fromBrightness returns dark and light presets', () {
      expect(LurpTheme.fromBrightness(Brightness.dark), LurpTheme.dark);
      expect(LurpTheme.fromBrightness(Brightness.light), LurpTheme.light);
    });

    test('copyWith overrides only specified fields', () {
      const customPrimary = Color(0xFF00AAFF);
      final custom = LurpTheme.dark.copyWith(primary: customPrimary);
      expect(custom.primary, customPrimary);
      expect(custom.background, LurpTheme.dark.background);
      expect(custom.brightness, Brightness.dark);
    });
  });

  group('Lurp.local widget', () {
    testWidgets('renders selection poll with title and options', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Lurp.local(post: makeSelectionPost(slug: 'abc')),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Best language?'), findsOneWidget);
      expect(find.text('Dart'), findsOneWidget);
      expect(find.text('Rust'), findsOneWidget);
    });

    testWidgets('renders thought post', (tester) async {
      final thoughtPost = LurpPost(
        id: 't-1',
        type: 'thought',
        state: 'visible',
        createdAt: DateTime(2026, 1, 1),
        commentCount: 0,
        upvoteCount: 0,
        downvoteCount: 0,
        creator: creator,
        topComments: [],
        media: [],
        siuRating: '',
        thought: ThoughtPost(text: 'Hello from Lurp!'),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Lurp.local(post: thoughtPost, theme: LurpTheme.light),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Hello from Lurp!'), findsOneWidget);
    });
  });
}
