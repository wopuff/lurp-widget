import 'package:lurp/src/core/config.dart';

/// Represents the creator of a post or comment.
class LurpUser {
  /// Creates a new [LurpUser] instance.
  ///
  /// If [flatUsername] is omitted, it defaults to [username].
  const LurpUser({
    required this.username,
    String? flatUsername,
  }) : flatUsername = flatUsername ?? username;

  /// The user's public display name.
  final String username;

  /// A simplified, lowercased version of the username used for URLs and routing.
  final String flatUsername;

  /// The relative URL route path for the user's profile page.
  String get path => '/u/$flatUsername';

  /// The absolute URL for the user's profile page.
  String get fullUrl => '${LurpConfig.baseUrl}/u/$flatUsername';

  /// The placeholder username used when an author is missing or deleted.
  static const String unknownUsername = '[unknown_user]';

  /// Returns true if this user represents an unknown or deleted user.
  bool get isUnknown => username.isEmpty || username == unknownUsername;
}
