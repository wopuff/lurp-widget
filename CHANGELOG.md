## 0.4.0
* **Breaking Change:** Renamed the `Lurp` constructor parameter `postId` to `id` (`Lurp(id: ...)`).
* **Breaking Change:** Trimmed `LurpPost` to only expose local/display parameters (`selection`, `slider`, `rating`, `thought`, plus optional `creator` and `createdAt`). Backend-only fields (`id`, `slug`, `commentCount`, `media`, etc.) are now hidden in an internal remote subclass, and `LurpPost.path`/`LurpPost.fullUrl` are nullable for local posts.
* **Breaking Change:** Changed `LurpPost.creator` and `Lurp.onCreatorTap` to use `String` (`username`) directly, and unexported internal `LurpUser`, `LurpComment`, and `LurpMedia` from `package:lurp/lurp.dart`.
* **Breaking Change:** Renamed `siuVote` to `userVote` on `SelectionPoll`, `SliderPoll`, and `RatingPoll`, and removed unused validation constants and `post_type.dart`.
* **Feature:** Added sensible optional defaults on `PollOption` (`key` defaults to `text`), `SelectionPoll` (`voteCount` auto-sums options), `SliderPoll`, and `RatingPoll`; added custom `valueStart`/`valueEnd`/`valueSegments` range rendering to `SliderWidget` & `SliderMarkers`; updated `RatingWidget` stars with a subtle `primary` outline; and made the post menu adaptively hide unavailable actions (or the menu button itself when empty).
* **Refactor:** Simplified the internal data layer by consolidating repository and usecase wrappers into `LurpApiService`, and removed unused `ReturnData` and `core/exceptions/` files.
* **Testing:** Added unit and widget tests for `LurpPost` / `LurpPostModel` slug parsing, `LurpTheme` presets, and `Lurp.local` rendering.

## 0.3.0
* **Breaking Change:** Migrated all Material imports from `package:flutter/material.dart` to `package:material_ui/material_ui.dart` (`^1.14.0`). Host applications must provide `material_ui` ancestors (such as `MaterialApp`, `Theme`, and `ScaffoldMessenger`) for proper theming and snackbar support.
* **Feature:** Added `LurpTheme` (with `LurpTheme.dark`, `LurpTheme.light`, `LurpTheme.fromBrightness`, and `copyWith`) so `Lurp` widgets use Lurp's default dark/light colors out of the box while inheriting the host app's typography and supporting global (`Lurp.initialize`) or per-widget theme overrides.
* **Feature:** Replaced the legacy post info bar and bottom sheet with a native anchored popup menu next to the post title (`@username`, `Open on Lurp`, `Share`, and post timestamp).
* **Feature:** Redesigned comment items with pill headers and `CustomDivider` separators, and capped the embedded comments sheet to the first page with a `"View more on Lurp"` / `"Comment on Lurp"` CTA button.
* **Refactor:** Restructured post content entities under a unified `PostContent` base class (`SelectionPoll`, `SliderPoll`, `RatingPoll`, `RankingPoll`, `ThoughtPost`) while keeping backwards-compatible getters and constructor parameters on `LurpPost`, and narrowed public exports in `lib/lurp.dart`.
* **Fixed:** Updated default web and API URLs to `https://www.lurp.se` and `https://www.lurp.se/api/posts/slug/<slug>`, parsed post `slug` for `post.path` / `post.fullUrl`, fixed a fixed-length list error in `GetTopComments`, and hid top comments for `Lurp.local`.
* **Maintenance:** Consolidated theme files, removed unused Dart files and SVG assets, fixed all deprecation warnings, updated package homepage URL to `https://www.lurp.se/en/developers`, and polished the example app.

## 0.2.0
* **Breaking Change:** Swapped the primary `Lurp` widget constructors: the default unnamed `Lurp(...)` constructor now fetches posts dynamically from the network via `postId`, and `Lurp.local(...)` renders pre-loaded local models.
* **Breaking Change:** Removed all development environment API parameters (`isProd` and the `dev.api.lurp.it` configuration) to route all network traffic directly to the production endpoint.
* **Feature:** Made the `apiKey` parameter optional in `Lurp.initialize(...)`. When provided, it is securely transmitted using a custom `Lurp-Access-Token` request header.
* **Refactor:** Reorganized the internal directory structure to follow Clean Architecture principles, grouping code under `src/core/`, `src/domain/`, `src/data/`, and `src/presentation/`.

## 0.1.0
* **Breaking Change (Namespacing Refactor):** Prefixed generic public classes and files with `Lurp` (e.g., `User` -> `LurpUser`, `Post` -> `LurpPost`, `Comment` -> `LurpComment`, `PostRepository` -> `LurpPostRepository`) to prevent namespace collisions when implementing the package in host applications.
* **Feature:** Upgraded `RatingWidget` to support custom layered SVG stars and animated wipe reveals utilizing `StarArtworkClipper` (with 0.55 visible ratio) and `IconAsset`.
* **Feature:** Added interactive state support to `RatingWidget` via self-contained StatefulWidget logic that triggers rating animations on click.
* **Dependency:** Added `flutter_svg` to `pubspec.yaml` to enable vector graphics support.
* **Testing:** Fixed the example app's test suite to use the updated class structure and verified everything with passing tests.

## 0.0.5
* **Refactored:** Replaced external `logger` package dependency with a lightweight, custom `LurpLogger` using `dart:developer` and `print` for Web support.
* **Dependency Update:** Upgraded `dio` constraint to `^5.6.0`.
* **Maintenance:** Cleaned up unused comments and updated description in `example/pubspec.yaml`.

## 0.0.4
* **Fixed:** Corrected `SocketException` handling for non-Web platforms by introducing platform-specific implementations for connection error detection.
* **Refactored:** Updated `ApiClient` to use platform-specific connection error checking instead of direct `dart:io` imports.
* **Maintenance:** Addressed `deprecated_member_use` lint for `cacheExtent` in `CommentsSectionContent`.

## 0.0.3
* **Fixed:** Configured `pubspec.yaml` settings to optimize pub points and fixed Dart `const` warning/lint errors.
* **Refactored:** Performed internal code refactoring across the codebase without changing external APIs or functionality.

## 0.0.2
* **Fixed:** Resolved `DioException` error by updating `dio` dependency constraint.
* **Added:** Full platform support declarations in `pubspec.yaml`.
* **Improved:** Added Dartdoc comments (`///`) to improve API readability.

## 0.0.1
* Initial release of the `lurp` package.
* Added `LurpPostWidget` to display polls and thought posts by ID.
* Standardized selection, slider, rating, and thought post components as read-only standard Flutter widgets.
