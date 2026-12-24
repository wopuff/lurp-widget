import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:lurp/src/core/assets.dart';
import 'package:lurp/src/core/config.dart';
import 'package:lurp/src/core/api/api_client.dart';
import 'package:lurp/src/core/theme/lurp_theme.dart';
import 'package:lurp/src/core/utils/color_utils.dart';
import 'package:lurp/src/core/utils/date_utils.dart';
import 'package:lurp/src/domain/entities/entities.dart';
import 'package:lurp/src/presentation/common/post_media_gallery.dart';
import 'package:lurp/src/presentation/common/progress_indicator.dart';
import 'package:lurp/src/data/lurp_api_service.dart';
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
  /// Fetches a post by its ID from the Lurp API and renders it.
  const Lurp({
    super.key,
    required String id,
    this.theme,
    this.onCreatorTap,
    this.onShareTap,
    this.onVote,
  }) : _post = null,
       _postId = id;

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

  /// Callback function triggered when the user taps on the post creator's username.
  final void Function(String username)? onCreatorTap;

  /// Callback function triggered when the user taps the share button on the post.
  final void Function(LurpPost post)? onShareTap;

  /// Callback function triggered when a user votes on any poll post.
  final void Function(LurpPost post)? onVote;

  @override
  State<Lurp> createState() => _LurpState();
}

class _LurpState extends State<Lurp> {
  Future<RemoteLurpPost?>? _postFuture;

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
      _postFuture = const LurpApiService().getPost(widget._postId!);
    } else {
      _postFuture = null;
    }
  }

  void _sharePost(BuildContext context, LurpPost post) {
    if (widget.onShareTap != null) {
      widget.onShareTap!(post);
    } else if (post.fullUrl != null) {
      Clipboard.setData(ClipboardData(text: post.fullUrl!));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Link copied to clipboard!'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  bool _hasCreator(LurpPost post) =>
      post.creator != null &&
      post.creator!.isNotEmpty &&
      post.creator != LurpUser.unknownUsername;

  bool _hasMenuItems(LurpPost post) =>
      _hasCreator(post) ||
      post.fullUrl != null ||
      widget.onShareTap != null ||
      post.createdAt != null;

  Future<void> _showPostMenu(BuildContext buttonContext, LurpPost post) async {
    final theme = Theme.of(buttonContext);
    final iconColor = theme.colorScheme.onSurface;
    final mutedColor = iconColor.dim(0.6);
    final textStyle = theme.textTheme.bodyMedium?.copyWith(color: iconColor);
    final mutedStyle = theme.textTheme.bodyMedium?.copyWith(color: mutedColor);

    final items = <PopupMenuEntry<String>>[
      if (_hasCreator(post))
        PopupMenuItem<String>(
          value: 'creator',
          enabled: widget.onCreatorTap != null || post is RemoteLurpPost,
          child: Row(
            spacing: 12,
            children: [
              Icon(Icons.person_outline, color: iconColor, size: 18),
              Text('@${post.creator!}', style: textStyle),
            ],
          ),
        ),
      if (post.fullUrl != null)
        PopupMenuItem<String>(
          value: 'open',
          child: Row(
            spacing: 12,
            children: [
              Icon(Icons.open_in_new, color: iconColor, size: 18),
              Text('Open on Lurp', style: textStyle),
            ],
          ),
        ),
      if (widget.onShareTap != null || post.fullUrl != null)
        PopupMenuItem<String>(
          value: 'share',
          child: Row(
            spacing: 12,
            children: [
              Icon(Icons.share_outlined, color: iconColor, size: 18),
              Text('Share', style: textStyle),
            ],
          ),
        ),
      if (post.createdAt != null)
        PopupMenuItem<String>(
          enabled: false,
          child: Row(
            spacing: 12,
            children: [
              Icon(Icons.schedule, color: mutedColor, size: 18),
              Text(DateFormat.dateToWords(post.createdAt!), style: mutedStyle),
            ],
          ),
        ),
    ];

    if (items.isEmpty) return;

    final renderBox = buttonContext.findRenderObject() as RenderBox;
    final overlay =
        Overlay.of(buttonContext).context.findRenderObject() as RenderBox;
    final position = RelativeRect.fromRect(
      Rect.fromPoints(
        renderBox.localToGlobal(
          Offset(0, renderBox.size.height + 4),
          ancestor: overlay,
        ),
        renderBox.localToGlobal(
          renderBox.size.bottomRight(const Offset(0, 4)),
          ancestor: overlay,
        ),
      ),
      Offset.zero & overlay.size,
    );

    final selected = await showMenu<String>(
      context: buttonContext,
      position: position,
      color: theme.colorScheme.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      items: items,
    );

    if (!mounted || selected == null) return;

    if (selected == 'open' && post.fullUrl != null) {
      await launchUrl(
        Uri.parse(post.fullUrl!),
        mode: LaunchMode.externalApplication,
      );
    } else if (selected == 'creator' && post.creator != null) {
      if (widget.onCreatorTap != null) {
        widget.onCreatorTap!(post.creator!);
      } else if (post is RemoteLurpPost && post.creatorUrl != null) {
        await launchUrl(
          Uri.parse(post.creatorUrl!),
          mode: LaunchMode.externalApplication,
        );
      }
    } else if (selected == 'share') {
      _sharePost(context, post);
    }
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
                if (_hasMenuItems(post)) ...[
                  const SizedBox(width: 8),
                  Builder(
                    builder: (buttonContext) => PostInfoBarButton(
                      iconAsset: Assets.menu,
                      iconSize: 15.5,
                      iconRotation: math.pi / 2,
                      action: () => _showPostMenu(buttonContext, post),
                    ),
                  ),
                ],
              ],
            ),
          )
        else if (_hasMenuItems(post)) ...[
          PostInfoBar(
            onMenuTap: (buttonContext) => _showPostMenu(buttonContext, post),
          ),
          const SizedBox(height: 6),
        ],

        // potential image (remote posts only)
        if (post is RemoteLurpPost && post.media.isNotEmpty)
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

        if (widget._post == null && post is RemoteLurpPost) ...[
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
    return LurpTheme.fromBrightness(
      isDark ? Brightness.dark : Brightness.light,
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeData = _resolveTheme(context).toThemeData(Theme.of(context));

    return Theme(
      data: themeData,
      child: Builder(
        builder: (context) {
          if (widget._post != null) {
            return _buildPostContent(context, widget._post!);
          }

          return FutureBuilder<RemoteLurpPost?>(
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
