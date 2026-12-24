import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:lurp/lurp.dart';
import 'package:lurp/src/data/models/lurp_post_model.dart';
import 'package:lurp/src/domain/entities/remote_lurp_post.dart';

void main() {
  const creator = 'tester';

  LurpPost makeSelectionPost({String? postCreator, DateTime? createdAt}) =>
      LurpPost(
        creator: postCreator,
        createdAt: createdAt,
        selection: SelectionPoll(
          title: 'Best language?',
          options: [
            PollOption(key: 'dart', text: 'Dart', voteCount: 10),
            PollOption(key: 'rust', text: 'Rust', voteCount: 5),
          ],
        ),
      );

  group('LurpPost & LurpPostModel', () {
    test('local LurpPost has null path/fullUrl and auto-sums selection votes', () {
      final local = makeSelectionPost();
      expect(local.path, isNull);
      expect(local.fullUrl, isNull);
      expect(local.selection?.voteCount, 15);
      expect(PollOption(text: 'Dart', voteCount: 1).key, 'Dart');
    });

    test('SliderPoll formats default 0..1 range on 0..10 scale and custom ranges as-is', () {
      final unitSlider = SliderPoll(
        title: 'Default scale',
        averageValue: 0.87,
        voteCount: 10,
      );
      expect(unitSlider.formattedAverage, '8.7');

      final customSlider = SliderPoll(
        title: 'Percent scale',
        averageValue: 73.5,
        voteCount: 10,
        valueStart: 0,
        valueEnd: 100,
      );
      expect(customSlider.formattedAverage, '73.5');
    });

    test('RemoteLurpPost uses slug in path and fullUrl, falling back to id', () {
      final withSlug = RemoteLurpPost(
        id: 'uuid-1234',
        slug: 'my-slug',
        commentCount: 2,
      );
      expect(withSlug.path, '/p/my-slug');
      expect(withSlug.fullUrl, '${Lurp.baseUrl}/p/my-slug');

      final withoutSlug = RemoteLurpPost(
        id: 'uuid-1234',
        commentCount: 0,
      );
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
      expect(entity.creator, 'alice');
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
            body: Lurp.local(
              post: makeSelectionPost(
                postCreator: creator,
                createdAt: DateTime(2026, 1, 1),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Best language?'), findsOneWidget);
      expect(find.text('Dart'), findsOneWidget);
      expect(find.text('Rust'), findsOneWidget);
    });

    testWidgets('renders minimal thought post without menu metadata', (
      tester,
    ) async {
      final thoughtPost = LurpPost(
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
