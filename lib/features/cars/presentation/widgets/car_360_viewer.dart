import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';

/// Interactive 360° car turntable viewer supporting smooth horizontal drag
/// rotation, frame pre-caching, auto-spin toggle, angle indicator, and
/// graceful loading/error fallbacks.
class Car360Viewer extends StatefulWidget {
  const Car360Viewer({
    super.key,
    required this.images,
    required this.brandName,
    this.height = 270,
  });

  final List<String> images;
  final String brandName;
  final double height;

  @override
  State<Car360Viewer> createState() => _Car360ViewerState();
}

class _Car360ViewerState extends State<Car360Viewer> {
  static const double _dragSensitivityPx = 10.0;
  static const Duration _autoRotateInterval = Duration(milliseconds: 115);

  int _currentIndex = 0;
  double _dragAccumulator = 0;
  bool _isAutoRotating = false;
  bool _didStartPrecache = false;
  Timer? _autoRotateTimer;

  int get _frameCount => widget.images.length;

  int get _currentDegrees {
    if (_frameCount <= 1) return 0;
    return ((_currentIndex / _frameCount) * 360).round() % 360;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_didStartPrecache && widget.images.isNotEmpty) {
      _didStartPrecache = true;
      _precacheFrames();
    }
  }

  void _precacheFrames() {
    for (final url in widget.images) {
      if (!mounted) return;
      precacheImage(
        CachedNetworkImageProvider(url),
        context,
        onError: (_, _) {},
      );
    }
  }

  void _stepFrame(int delta) {
    if (_frameCount <= 1 || !mounted) return;
    setState(() {
      _currentIndex = (_currentIndex + delta) % _frameCount;
      if (_currentIndex < 0) {
        _currentIndex += _frameCount;
      }
    });
  }

  void _toggleAutoRotate() {
    if (_frameCount <= 1) return;
    if (_isAutoRotating) {
      _stopAutoRotate();
    } else {
      _startAutoRotate();
    }
  }

  void _startAutoRotate() {
    _autoRotateTimer?.cancel();
    setState(() {
      _isAutoRotating = true;
    });
    _autoRotateTimer = Timer.periodic(_autoRotateInterval, (_) {
      if (!mounted) {
        _autoRotateTimer?.cancel();
        return;
      }
      _stepFrame(1);
    });
  }

  void _stopAutoRotate({bool updateState = true}) {
    _autoRotateTimer?.cancel();
    _autoRotateTimer = null;
    if (updateState && mounted && _isAutoRotating) {
      setState(() {
        _isAutoRotating = false;
      });
    }
  }

  void _onHorizontalDragStart(DragStartDetails details) {
    _dragAccumulator = 0;
    if (_isAutoRotating) {
      _stopAutoRotate();
    }
  }

  void _onHorizontalDragUpdate(DragUpdateDetails details) {
    if (_frameCount <= 1) return;
    _dragAccumulator += details.delta.dx;
    if (_dragAccumulator.abs() >= _dragSensitivityPx) {
      final steps = (_dragAccumulator / _dragSensitivityPx).truncate();
      _dragAccumulator -= steps * _dragSensitivityPx;
      // Invert index step so swiping right rotates the car to the right
      // and swiping left rotates it to the left naturally.
      _stepFrame(-steps);
    }
  }

  void _onHorizontalDragEnd(DragEndDetails details) {
    _dragAccumulator = 0;
  }

  @override
  void didUpdateWidget(covariant Car360Viewer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.images.length != widget.images.length) {
      _currentIndex = 0;
      _didStartPrecache = false;
    }
  }

  @override
  void dispose() {
    _stopAutoRotate(updateState: false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final hasImages = widget.images.isNotEmpty;
    final progressValue =
        _frameCount > 1 ? (_currentIndex + 1) / _frameCount : 1.0;

    return Container(
      height: widget.height,
      width: double.infinity,
      color: AppColors.charcoalDark,
      child: Stack(
        fit: StackFit.expand,
        children: [
          GestureDetector(
            key: const ValueKey('car_360_gesture_area'),
            behavior: HitTestBehavior.opaque,
            onHorizontalDragStart: _onHorizontalDragStart,
            onHorizontalDragUpdate: _onHorizontalDragUpdate,
            onHorizontalDragEnd: _onHorizontalDragEnd,
            child: hasImages
                ? IndexedStack(
                    index: _currentIndex.clamp(0, _frameCount - 1),
                    children: List.generate(_frameCount, (index) {
                      return CachedNetworkImage(
                        imageUrl: widget.images[index],
                        fit: BoxFit.cover,
                        width: double.infinity,
                        height: widget.height,
                        fadeInDuration: Duration.zero,
                        fadeOutDuration: Duration.zero,
                        placeholder: (context, url) => _ViewerFallback(
                          brandName: widget.brandName,
                          showLoading: true,
                        ),
                        errorWidget: (context, url, error) => _ViewerFallback(
                          brandName: widget.brandName,
                          showLoading: false,
                        ),
                      );
                    }),
                  )
                : _ViewerFallback(
                    brandName: widget.brandName,
                    showLoading: false,
                  ),
          ),

          // Top and bottom gradient scrims for crisp badge/hint legibility.
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.charcoalDark.withValues(alpha: 0.48),
                      Colors.transparent,
                      AppColors.charcoalDark.withValues(alpha: 0.72),
                    ],
                    stops: const [0.0, 0.45, 1.0],
                  ),
                ),
              ),
            ),
          ),

          // Floating 360° badge + live angle indicator at top-start.
          PositionedDirectional(
            top: 14,
            start: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.charcoalDark.withValues(alpha: 0.82),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.24),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.threesixty_rounded,
                    color: AppColors.primaryOrangeLight,
                    size: 18,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '360°',
                    style: textTheme.labelMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    width: 1,
                    height: 12,
                    color: Colors.white.withValues(alpha: 0.3),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '$_currentDegrees°',
                    key: const ValueKey('car_360_degree_label'),
                    style: textTheme.labelSmall?.copyWith(
                      color: AppColors.primaryOrangeTint,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Auto-Rotate toggle button at top-end.
          PositionedDirectional(
            top: 14,
            end: 16,
            child: Material(
              color: _isAutoRotating
                  ? AppColors.primaryOrange
                  : AppColors.charcoalDark.withValues(alpha: 0.82),
              borderRadius: BorderRadius.circular(999),
              child: InkWell(
                key: const ValueKey('car_360_autorotate_button'),
                borderRadius: BorderRadius.circular(999),
                onTap: _toggleAutoRotate,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _isAutoRotating
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _isAutoRotating ? 'إيقاف' : 'دوران تلقائي',
                        style: textTheme.labelSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Bottom drag hint and smooth 360° orbit progress bar.
          Positioned(
            left: 16,
            right: 16,
            bottom: 14,
            child: IgnorePointer(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.swipe_rounded,
                        color: Colors.white70,
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'اسحب لليمين أو اليسار لتدوير السيارة 360°',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.labelSmall?.copyWith(
                            color: Colors.white.withValues(alpha: 0.92),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (_frameCount > 1) ...[
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: SizedBox(
                        width: 180,
                        height: 4,
                        child: LinearProgressIndicator(
                          value: progressValue,
                          backgroundColor: Colors.white.withValues(alpha: 0.28),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.primaryOrangeLight,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ViewerFallback extends StatelessWidget {
  const _ViewerFallback({
    required this.brandName,
    required this.showLoading,
  });

  final String brandName;
  final bool showLoading;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            AppColors.charcoalDark,
            AppColors.charcoalLight,
          ],
        ),
      ),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showLoading)
            const SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: Colors.white70,
              ),
            )
          else
            const Icon(
              Icons.directions_car_filled_rounded,
              size: 56,
              color: Colors.white54,
            ),
          const SizedBox(height: 8),
          Text(
            brandName,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.white70,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}
