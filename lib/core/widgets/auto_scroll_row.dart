import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// A lightweight, RTL-safe continuous horizontal auto-scrolling strip.
///
/// Duplicates its children to create a seamless infinite marquee loop,
/// pauses gracefully when the user touches or drags the strip, and cleans up
/// all timers and its [ScrollController] safely on dispose.
class AutoScrollRow extends StatefulWidget {
  const AutoScrollRow({
    super.key,
    required this.itemCount,
    required this.itemWidth,
    required this.height,
    required this.itemBuilder,
    this.itemSpacing = 12,
    this.speedPixelsPerSecond = 34,
    this.padding = const EdgeInsets.symmetric(horizontal: 20),
    this.resumeDelay = const Duration(milliseconds: 1400),
  });

  final int itemCount;
  final double itemWidth;
  final double height;
  final IndexedWidgetBuilder itemBuilder;
  final double itemSpacing;
  final double speedPixelsPerSecond;
  final EdgeInsetsGeometry padding;
  final Duration resumeDelay;

  @override
  State<AutoScrollRow> createState() => _AutoScrollRowState();
}

class _AutoScrollRowState extends State<AutoScrollRow> {
  static const int _loopCopies = 4;
  static const Duration _tickInterval = Duration(milliseconds: 32);

  late final ScrollController _scrollController;
  Timer? _scrollTimer;
  Timer? _resumeTimer;
  bool _isPaused = false;

  double get _singleCycleExtent =>
      widget.itemCount * (widget.itemWidth + widget.itemSpacing);

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _startAutoScroll();
      }
    });
  }

  void _startAutoScroll() {
    _scrollTimer?.cancel();
    if (widget.itemCount <= 1 || widget.speedPixelsPerSecond <= 0) {
      return;
    }

    final step =
        widget.speedPixelsPerSecond * (_tickInterval.inMilliseconds / 1000.0);

    _scrollTimer = Timer.periodic(_tickInterval, (_) {
      if (!mounted || _isPaused || !_scrollController.hasClients) {
        return;
      }

      if (_scrollController.positions.length != 1) {
        return;
      }

      final position = _scrollController.position;
      if (!position.hasContentDimensions || position.maxScrollExtent <= 0) {
        return;
      }

      final cycleExtent = _singleCycleExtent;
      final nextOffset = _scrollController.offset + step;

      if (cycleExtent > 0 && nextOffset >= cycleExtent) {
        final wrappedOffset = (nextOffset - cycleExtent).clamp(
          0.0,
          position.maxScrollExtent,
        );
        _scrollController.jumpTo(wrappedOffset);
      } else if (nextOffset >= position.maxScrollExtent) {
        _scrollController.jumpTo(0.0);
      } else {
        _scrollController.jumpTo(nextOffset);
      }
    });
  }

  void _pauseScrolling() {
    _resumeTimer?.cancel();
    _isPaused = true;
  }

  void _scheduleResume() {
    _resumeTimer?.cancel();
    _resumeTimer = Timer(widget.resumeDelay, () {
      if (mounted) {
        _isPaused = false;
      }
    });
  }

  @override
  void didUpdateWidget(covariant AutoScrollRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.itemCount != widget.itemCount ||
        oldWidget.speedPixelsPerSecond != widget.speedPixelsPerSecond) {
      _startAutoScroll();
    }
  }

  @override
  void dispose() {
    _scrollTimer?.cancel();
    _resumeTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.itemCount == 0) {
      return SizedBox(height: widget.height);
    }

    final totalCount =
        widget.itemCount > 1 ? widget.itemCount * _loopCopies : 1;

    return SizedBox(
      height: widget.height,
      child: Listener(
        onPointerDown: (_) => _pauseScrolling(),
        onPointerUp: (_) => _scheduleResume(),
        onPointerCancel: (_) => _scheduleResume(),
        child: NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            if (notification is ScrollStartNotification &&
                notification.dragDetails != null) {
              _pauseScrolling();
            } else if (notification is ScrollEndNotification) {
              _scheduleResume();
            }
            return false;
          },
          child: ListView.separated(
            controller: _scrollController,
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: widget.padding,
            itemCount: totalCount,
            separatorBuilder: (_, _) => SizedBox(width: widget.itemSpacing),
            itemBuilder: (context, index) {
              final realIndex = index % widget.itemCount;
              return SizedBox(
                width: widget.itemWidth,
                child: widget.itemBuilder(context, realIndex),
              );
            },
          ),
        ),
      ),
    );
  }
}
