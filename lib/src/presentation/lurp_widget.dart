import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'package:lurp/src/core/assets.dart';
import 'package:lurp/src/core/config.dart';
import 'package:lurp/src/core/api/api_client.dart';
import 'package:lurp/src/core/theme/lurp_theme.dart';
import 'package:lurp/src/domain/entities/entities.dart';
import 'package:lurp/src/presentation/common/bottom_sheet.dart';
import 'package:lurp/src/presentation/common/icon_asset.dart';
import 'package:lurp/src/presentation/common/post_media_gallery.dart';
import 'package:lurp/src/presentation/common/progress_indicator.dart';
import 'package:lurp/src/data/repositories/lurp_post_repository_impl.dart';
import 'package:lurp/src/domain/usecases/get_post.dart';
import 'package:lurp/src/presentation/comments/top_comments.dart';
import 'package:lurp/src/presentation/posts/rating/rating_widget.dart';
import 'package:lurp/src/presentation/posts/selection/selection_widget.dart';
import 'package:lurp/src/presentation/posts/slider/slider_widget.dart';
import 'package:lurp/src/presentation/posts/thought/thought_widget.dart';
import 'package:lurp/src/presentation/posts/shared/infobar.dart';
import 'package:lurp/src/presentation/posts/shared/infobar_button.dart';
import 'package:lurp/src/presentation/posts/shared/post_title.dart';

/// A widget that displays a [LurpPost]. It can either render a local/in-memory `LurpPost` model
/// immediately or fetch a post by its ID dynamically from the Lurp API.
class Lurp extends StatefulWidget {
  /// Renders a post directly using the provided [LurpPost] entity.
  const Lurp.local({
    super.key,
    required LurpPost post,
    this.theme,
    this.onCreatorTap,
    this.onShareTap,
    this.onVote,
  }) : _post = post,
       _postId = null;

  /// Fetches a post by its ID from the Lurp API and renders it.
  const Lurp({
    super.key,
    required String postId,
    this.theme,
    this.onCreatorTap,
    this.onShareTap,
    this.onVote,
  }) : _post = null,
       _postId = postId;

  /// Initializes the Lurp configuration and network clients.
  ///
  /// Optionally accepts an [apiKey] to authenticate requests and a default
  /// [theme] applied to all [Lurp] widgets unless overridden per widget.
  static void initialize({String? apiKey, LurpTheme? theme}) {
    ApiClient.initialize(apiKey: apiKey);
    if (theme != null) {
      LurpConfig.defaultTheme = theme;
    }
  }

  /// The web base URL used for posts and profile links.
  static String get baseUrl => LurpConfig.baseUrl;
  static set baseUrl(String value) => LurpConfig.baseUrl = value;

  /// Optional color scheme override for this widget.
  ///
  /// Falls back to the default theme passed to [Lurp.initialize], or Lurp's
  /// built-in dark/light theme based on ambient/platform brightness.
  final LurpTheme? theme;

  final LurpPost? _post;
  final String? _postId;

  /// Callback function triggered when the user taps on the post creator's avatar or username.
  final void Function(LurpUser creator)? onCreatorTap;

  /// Callback function triggered when the user taps the share button on the post.
  final void Function(LurpPost post)? onShareTap;

  /// Callback function triggered when a user votes on any poll post.
  final void Function(LurpPost post)? onVote;

  @override
  State<Lurp> createState() => _LurpState();
}

class _LurpState extends State<Lurp> {
  Future<LurpPost?>? _postFuture;

  @override
  void initState() {
    super.initState();
    _loadPost();
  }

  @override
  void didUpdateWidget(covariant Lurp oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget._postId != widget._postId) {
      _loadPost();
    }
  }

  void _loadPost() {
    if (widget._postId != null) {
      final getPost = GetPost(repository: LurpPostRepositoryImpl());
      _postFuture = getPost.call(widget._postId!);
    } else {
      _postFuture = null;
    }
  }

  void _sharePost(BuildContext context, LurpPost post) {
    if (widget.onShareTap != null) {
      widget.onShareTap!(post);
    } else {
      Clipboard.setData(ClipboardData(text: post.fullUrl));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Link copied to clipboard!'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  void _showInfoSheet(BuildContext context, LurpPost post) {
    final iconColor = Theme.of(context).colorScheme.onSurface;
    CustomBottomSheet(
      title: 'Post',
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.onCreatorTap != null)
            BottomMenuItem(
              icon: IconAsset(Assets.profile, color: iconColor, size: 20),
              text: post.creator.username,
              action: () {
                Navigator.of(context).pop();
                widget.onCreatorTap!(post.creator);
              },
            ),
          BottomMenuItem(
            icon: IconAsset(Assets.share, color: iconColor, size: 20),
            text: 'Share',
            action: () {
              Navigator.of(context).pop();
              _sharePost(context, post);
            },
          ),
        ],
      ),
    ).show(context);
  }

  Widget _buildPostContent(BuildContext context, LurpPost post) {
    if (!post.hasContent) {
      return Center(
        child: Container(
          padding: const EdgeInsets.all(12.5),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.secondary,
            borderRadius: BorderRadius.circular(12.5),
          ),
          child: const Text('This post isn\'t available.'),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // title + menu button (aligned top right)
        if (post.title != null)
          Padding(
            padding: const EdgeInsets.only(left: 10.0, right: 10.0, bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: PostTitle(title: post.title!)),
                const SizedBox(width: 8),
                PostInfoBarButton(
                  iconAsset: Assets.menu,
                  iconSize: 15.5,
                  iconRotation: math.pi / 2,
                  action: () => _showInfoSheet(context, post),
                ),
              ],
            ),
          )
        else ...[
          PostInfoBar(showInfoSheet: () => _showInfoSheet(context, post)),
          const SizedBox(height: 6),
        ],

        // potential image
        if (post.media.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(left: 10.0, right: 10.0, bottom: 10),
            child: PostMediaGallery(post: post),
          ),

        // content
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10.0),
          child: Builder(
            builder: (context) {
              final isInteractive = widget.onVote != null;
              final hasVoted =
                  post.content is Poll && (post.content as Poll).hasVoted;
              final showResults = !isInteractive || hasVoted;

              if (post.isThought) return ThoughtWidget(thought: post.thought!);
              if (post.isSelection) {
                return SelectionWidget(
                  post: post,
                  showResults: showResults,
                  onVote: isInteractive && !hasVoted
                      ? (option) {
                          setState(() {
                            post.addVote(option, null);
                          });
                          widget.onVote?.call(post);
                        }
                      : null,
                );
              }
              if (post.isSlider) {
                return SliderWidget(
                  post: post,
                  showResults: showResults,
                  onVote: isInteractive && !hasVoted
                      ? (value) {
                          setState(() {
                            post.addVote(null, value);
                          });
                          widget.onVote?.call(post);
                        }
                      : null,
                );
              }
              if (post.isRating) {
                return RatingWidget(
                  post: post,
                  showResults: showResults,
                  onVote: isInteractive && !hasVoted
                      ? (value) {
                          setState(() {
                            post.addVote(null, value.toDouble());
                          });
                          widget.onVote?.call(post);
                        }
                      : null,
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ),

        if (widget._post == null) ...[
          const SizedBox(height: 7),

          // top comments
          PostTopComments(post: post),
        ],
      ],
    );
  }

  LurpTheme _resolveTheme(BuildContext context) {
    if (widget.theme != null) return widget.theme!;
    if (LurpConfig.defaultTheme != null) return LurpConfig.defaultTheme!;
    final isDark =
        Theme.of(context).brightness == Brightness.dark ||
        MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    return LurpTheme.fromBrightness(isDark ? Brightness.dark : Brightness.light);
  }

  @override
  Widget build(BuildContext context) {
    final themeData = _resolveTheme(context).toThemeData();

    return Theme(
      data: themeData,
      child: Builder(
        builder: (context) {
          if (widget._post != null) {
            return _buildPostContent(context, widget._post!);
          }

          return FutureBuilder<LurpPost?>(
            future: _postFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(20.0),
                    child: CustomProgressIndicator(),
                  ),
                );
              }
              if (snapshot.hasError ||
                  !snapshot.hasData ||
                  snapshot.data == null) {
                return Center(
                  child: Container(
                    padding: const EdgeInsets.all(12.5),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.secondary,
                      borderRadius: BorderRadius.circular(12.5),
                    ),
                    child: Text(
                      'This post isn\'t available.',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSecondary,
                      ),
                    ),
                  ),
                );
              }
              return _buildPostContent(context, snapshot.data!);
            },
          );
        },
      ),
    );
  }
}
