import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:gt_mobile_foundation/foundation.dart';
import 'package:gt_mobile_ui/gt_mobile_ui.dart';

/// A primary slide widget used to display content in a story-like lesson viewer.
///
/// It supports rendering different types of content (text, images, audio/visual)
/// based on the provided [GtLessonSlideData], and handles user interactions
/// for navigating between slides.
class GtLessonSlide extends GtStatefulWidget {
  /// Callback triggered when the user taps on the right side of the slide.
  final OnPressed onTapNext;

  /// Callback triggered when the user taps on the left side of the slide.
  final OnPressed onTapPrev;

  /// Callback triggered when the user presses and holds on the slide.
  final OnPressed onLongPressDown;

  /// Callback triggered when the user releases a long press.
  final OnPressed onLongPressUp;

  /// Optional callback triggered when the user swipes down on the slide.
  final OnPressed? onSwipeDown;

  /// The controller managing slide navigation and media playback for audio-visual slides.
  final GtLessonslideController controller;

  /// The color of the slide indicator.
  final Color? indicatorColor;

  /// Creates a [GtLessonSlide].
  const GtLessonSlide({
    super.key,
    required this.onTapNext,
    required this.onTapPrev,
    required this.onLongPressDown,
    required this.onLongPressUp,
    required this.controller,
    this.onSwipeDown,
    this.indicatorColor,
  });

  @override
  State<GtLessonSlide> createState() => _GtLessonSlideState();
}

/// The state for [GtLessonSlide], which also offers its touch gestures to
/// screen readers as named actions.
class _GtLessonSlideState extends State<GtLessonSlide> {
  /// Holds keyboard focus, so the slide answers the space and arrow keys.
  late final FocusNode _focusNode;

  /// Whether the slide was paused through its screen-reader action, so the
  /// action offered next is Resume.
  bool _paused = false;

  /// Read live rather than cached in [initState].
  ///
  /// This state is keyed by slide index, so it survives a
  /// [GtLessonslideController.updateSlides] that swaps the content behind the
  /// current index. A value captured once would keep rendering the old slide.
  GtLessonSlideData get data => widget.controller.currentSlide;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  /// Pauses the slide while the space bar is held, as a long press does.
  void _handleKeyDown(KeyEvent event) {
    final key = event.logicalKey;
    if (key != LogicalKeyboardKey.space) return;
    widget.onLongPressDown();
  }

  /// Goes back on the left arrow, forward on the right arrow, and resumes the
  /// slide when the space bar is released.
  void _handleKeyUp(KeyEvent event) {
    final key = event.logicalKey;
    switch (key) {
      case LogicalKeyboardKey.arrowLeft:
        widget.onTapPrev();
        break;
      case LogicalKeyboardKey.arrowRight:
        widget.onTapNext();
        break;
      case LogicalKeyboardKey.space:
        widget.onLongPressUp();
        break;
      default:
    }
  }

  /// Pauses the slide for a screen reader, which cannot hold a long press.
  void _pause() {
    widget.onLongPressDown();
    setState(() => _paused = true);
  }

  /// Resumes the slide paused by [_pause].
  void _resume() {
    widget.onLongPressUp();
    setState(() => _paused = false);
  }

  @override
  Widget build(BuildContext context) {
    final onSwipeDown = widget.onSwipeDown;

    // The touch zones split the slide at 45% of its width, and a screen
    // reader's double tap lands in the middle, so it could only ever go
    // forward. The gestures are offered as named actions instead.
    return Semantics(
      container: true,
      customSemanticsActions: {
        CustomSemanticsAction(label: GtA11yStrings.previousSlide):
            widget.onTapPrev,
        CustomSemanticsAction(label: GtA11yStrings.nextSlide): widget.onTapNext,
        if (_paused)
          CustomSemanticsAction(label: GtA11yStrings.resume): _resume
        else
          CustomSemanticsAction(label: GtA11yStrings.pause): _pause,
      },
      onDismiss: onSwipeDown,
      child: KeyboardListener(
        focusNode: _focusNode,
        autofocus: true,
        onKeyEvent: (event) {
          if (event is KeyDownEvent) _handleKeyDown(event);
          if (event is KeyUpEvent) _handleKeyUp(event);
        },
        child: LayoutBuilder(
          builder: (context, constraints) {
            return GestureDetector(
              behavior: .opaque,
              excludeFromSemantics: true,
              onLongPressDown: (details) => widget.onLongPressDown(),
              onLongPressUp: widget.onLongPressUp,
              onTapDown: (details) {
                final x = details.localPosition.dx;
                final isLeft = x < (constraints.maxWidth * .45);
                if (isLeft) return widget.onTapPrev();
                widget.onTapNext();
              },
              onVerticalDragEnd: (details) {
                final velocity = details.primaryVelocity ?? 0;
                if (velocity > 100) {
                  widget.onSwipeDown?.call();
                }
              },
              child: Column(
                crossAxisAlignment: .stretch,
                children: [
                  const GtGap.ySectionLg(),
                  GtLessonSlideTitle(
                    data.header,
                    key: ValueKey(('title', data.header)),
                    color: data.contentColor,
                  ),
                  Expanded(
                    child: Builder(
                      builder: (context) {
                        return switch (data.slideType) {
                          .image => GtImage(
                            key: ValueKey(('img', data.media)),
                            fit: .contain,
                            useDefaultSize: false,
                            alignment: data.imageAlignment ?? .center,
                            width: data.imageSize,
                            height: data.imageSize,
                            image: data.media as AppImageData,
                            semanticsLabel: data.imageSemanticsLabel,
                            isDecorative: data.imageSemanticsLabel == null,
                          ),
                          .text => SingleChildScrollView(
                            padding: context.insets.symmetricDp(
                              vertical: 20.px,
                              horizontal: 16.px,
                            ),
                            child: Center(
                              child: GtRichText(
                                data.text,
                                key: ValueKey(('txt', data.text)),
                                textAlign: .center,
                                style: context.textStyles.bodyM(
                                  color: data.contentColor,
                                ),
                              ),
                            ),
                          ),
                          .audioVisual => GtLessonSlideMedia(
                            data.media as AppAvData,
                            key: ValueKey(('media', data.media)),
                            controller: widget.controller,
                          ),
                        };
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// A widget responsible for rendering a slide's background image with optional animations.
class GtLessonSlideBackground extends GtStatelessWidget {
  /// The background image configuration data.
  final GtLessonSlideImage data;

  /// Creates a [GtLessonSlideBackground].
  const GtLessonSlideBackground(this.data, {super.key});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder(
      tween: Tween<Offset>(
        begin: data.animate ? .zero : data.offset,
        end: data.offset,
      ),
      duration: context.motionDuration(500.milliseconds),
      builder: (_, offset, child) {
        final matrix = Matrix4.diagonal3Values(1, 1, 1)
          ..translateByDouble(offset.dx, offset.dy, 0, 1)
          ..rotateZ(data.rotation);
        return Transform(
          transform: matrix,
          alignment: Alignment.center,
          child: GtImage(
            image: data.image,
            alignment: data.alignment,
            fit: data.fit,
            width: data.width,
            height: data.height,
            useDefaultSize: false,
            isDecorative: true,
          ),
        );
      },
    );
  }
}

/// A widget responsible for rendering and controlling audio or video media on a slide.
///
/// It integrates with [MediaPlayerService] and automatically plays/pauses media
/// based on the slide's [isActive] state and the app's lifecycle.
class GtLessonSlideMedia extends GtStatefulWidget {
  /// The audio/visual media data to display.
  final AppAvData data;

  /// The controller managing slide navigation and media playback for audio-visual slides.
  final GtLessonslideController controller;

  /// Creates a [GtLessonSlideMedia].
  const GtLessonSlideMedia(this.data, {super.key, required this.controller});

  @override
  State<GtLessonSlideMedia> createState() => _GtLessonSlideMediaState();
}

/// The state for [GtLessonSlideMedia], which plays the media while the app is
/// in the foreground and pauses it otherwise.
class _GtLessonSlideMediaState extends State<GtLessonSlideMedia>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    // Without this the binding retains this state, and through it the slide
    // controller and its media player, for the lifetime of the app.
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!mounted) return;

    switch (state) {
      case AppLifecycleState.resumed:
        widget.controller.play();
        break;
      default:
        widget.controller.pause();
    }
  }

  @override
  Widget build(BuildContext context) {
    final source = widget.controller.mediaSource;
    if (source == null) return const Offstage();

    return Center(
      child: IgnorePointer(
        // Keyed on the controller instance, not the source: `MediaSource` is
        // value equatable, so reloading the same media yields an equal source
        // carrying a brand new controller, and a value key would hand that
        // controller to the subtree built around the disposed one.
        key: ObjectKey(source.video ?? source.youtube ?? source),
        child: Builder(
          builder: (context) {
            if (source.isVideo) return GtVideoPlayer(source.video!);
            if (source.isYoutube) return GtYoutubePlayer(source.youtube!);

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}

/// A widget responsible for rendering the slide's header/title section.
///
/// Includes support for a main title and subtitle, with optional embedded card styling
/// and entry animations based on the [GtLessonSlideHeader] configuration.
class GtLessonSlideTitle extends GtStatelessWidget {
  /// The header configuration data for the slide.
  final GtLessonSlideHeader data;

  /// An optional color overriding the palette default for both lines.
  ///
  /// See [GtLessonSlideData.contentColor].
  final Color? color;

  /// Creates a [GtLessonSlideTitle].
  const GtLessonSlideTitle(this.data, {super.key, this.color});

  @override
  Widget build(BuildContext context) {
    final styles = context.textStyles;
    final titleStyle = styles.h5(color: color);
    final subStyle = styles.labelS(color: color, weight: .w500);

    return Padding(
      padding: context.insets.defaultHorizontalInsets,
      child: Column(
        crossAxisAlignment: .start,
        spacing: context.spacingMd,
        children: [
          GtText(
            data.title,
            style: titleStyle,
            maxLines: 2,
            overflow: .ellipsis,
          ),
          GtText(
            data.subTitle,
            style: subStyle,
            maxLines: 4,
            overflow: .ellipsis,
          ),
        ],
      ),
    );
  }
}
