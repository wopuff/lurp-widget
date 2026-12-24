import 'package:lurp/src/domain/entities/posts/post_content.dart';

/// Represents a simple text post (thought).
class ThoughtPost extends PostContent {
  /// Creates a new [ThoughtPost] instance with the specified [text].
  ThoughtPost({required this.text});

  /// The main text content of the thought post.
  final String text;
}
