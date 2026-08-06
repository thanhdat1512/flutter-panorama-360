// import 'dart:math' as math;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/space_model.dart';
import '../theme/app_theme.dart';
import 'glass_container.dart';

/// Centralized Controller for 360 Panorama View
/// Supports synchronizing multiple views (e.g. Standard Mode & Dual-Eye VR Stereo Mode)
class PanoramaViewController extends ChangeNotifier {
  double _yaw;
  double _pitch;
  double _zoom;
  bool _isAutoRotating;

  PanoramaViewController({
    double initialYaw = 0.33,
    double initialPitch = 0.0,
    double initialZoom = 1.0,
    bool autoRotate = false,
  })  : _yaw = initialYaw % 1.0,
        _pitch = initialPitch.clamp(-0.35, 0.35),
        _zoom = initialZoom.clamp(0.7, 2.5),
        _isAutoRotating = autoRotate;

  double get yaw => _yaw;
  double get pitch => _pitch;
  double get zoom => _zoom;
  bool get isAutoRotating => _isAutoRotating;

  void setView({double? yaw, double? pitch, double? zoom}) {
    bool changed = false;
    if (yaw != null) {
      _yaw = (yaw % 1.0 + 1.0) % 1.0;
      changed = true;
    }
    if (pitch != null) {
      _pitch = pitch.clamp(-0.35, 0.35);
      changed = true;
    }
    if (zoom != null) {
      _zoom = zoom.clamp(0.7, 2.5);
      changed = true;
    }
    if (changed) notifyListeners();
  }

  /// 1:1 Direct Finger/Mouse Tracking Pan
  void pan(double deltaPixelsX, double deltaPixelsY, double panoWidth, double panoHeight) {
    if (panoWidth <= 0 || panoHeight <= 0) return;

    // Exact 1:1 tracking: delta angle = delta pixels / total circumference
    final deltaYaw = deltaPixelsX / panoWidth;
    final deltaPitch = (deltaPixelsY / panoHeight) * 0.85;

    _yaw = (_yaw - deltaYaw) % 1.0;
    if (_yaw < 0) _yaw += 1.0;

    _pitch = (_pitch + deltaPitch).clamp(-0.35, 0.35);
    notifyListeners();
  }

  void zoomBy(double factor) {
    _zoom = (_zoom * factor).clamp(0.7, 2.5);
    notifyListeners();
  }

  void zoomIn() => zoomBy(1.15);
  void zoomOut() => zoomBy(1 / 1.15);

  void resetView([double defaultYaw = 0.33]) {
    _yaw = defaultYaw % 1.0;
    _pitch = 0.0;
    _zoom = 1.0;
    notifyListeners();
  }

  void setAutoRotate(bool active) {
    if (_isAutoRotating != active) {
      _isAutoRotating = active;
      notifyListeners();
    }
  }

  void toggleAutoRotate() {
    _isAutoRotating = !_isAutoRotating;
    notifyListeners();
  }

  void tickAutoRotate(double step) {
    if (_isAutoRotating) {
      _yaw = (_yaw + step) % 1.0;
      notifyListeners();
    }
  }
}

class PanoramaCanvas extends StatefulWidget {
  final String panoramaImageUrl;
  final List<Hotspot> hotspots;
  final Function(Hotspot) onHotspotTap;
  final PanoramaViewController controller;
  final double eyeStereoOffset; // Stereo disparity offset for VR (e.g. -0.003 for left, +0.003 for right)
  final bool showReticle; // Show center crosshair for VR mode
  final bool enableGestures;

  const PanoramaCanvas({
    super.key,
    required this.panoramaImageUrl,
    required this.hotspots,
    required this.onHotspotTap,
    required this.controller,
    this.eyeStereoOffset = 0.0,
    this.showReticle = false,
    this.enableGestures = true,
  });

  @override
  State<PanoramaCanvas> createState() => _PanoramaCanvasState();
}

class _PanoramaCanvasState extends State<PanoramaCanvas>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _autoRotateController;
  late AnimationController _inertiaAnimationController;

  Offset _lastFocalPoint = Offset.zero;
  double _lastScale = 1.0;
  bool _isInteracting = false;

  double _startInertiaYaw = 0.0;
  double _targetInertiaYaw = 0.0;
  double _startInertiaPitch = 0.0;
  double _targetInertiaPitch = 0.0;

  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onControllerUpdate);

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat();

    _autoRotateController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 16),
    )..addListener(_handleAutoRotateTick);

    if (widget.controller.isAutoRotating) {
      _autoRotateController.repeat();
    }

    _inertiaAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    )..addListener(_handleInertiaAnimationTick);
  }

  @override
  void didUpdateWidget(PanoramaCanvas oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onControllerUpdate);
      widget.controller.addListener(_onControllerUpdate);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerUpdate);
    _pulseController.dispose();
    _autoRotateController.dispose();
    _inertiaAnimationController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onControllerUpdate() {
    if (mounted) {
      if (widget.controller.isAutoRotating && !_autoRotateController.isAnimating) {
        _autoRotateController.repeat();
      } else if (!widget.controller.isAutoRotating && _autoRotateController.isAnimating) {
        _autoRotateController.stop();
      }
      setState(() {});
    }
  }

  void _handleAutoRotateTick() {
    if (widget.controller.isAutoRotating && !_isInteracting && !_inertiaAnimationController.isAnimating) {
      // Gentle, smooth 60fps auto-rotation
      widget.controller.tickAutoRotate(0.0003);
    }
  }

  void _handleInertiaAnimationTick() {
    if (!_isInteracting) {
      final curveValue = Curves.easeOutCubic.transform(_inertiaAnimationController.value);
      final newYaw = (_startInertiaYaw + (_targetInertiaYaw - _startInertiaYaw) * curveValue) % 1.0;
      final newPitch = (_startInertiaPitch + (_targetInertiaPitch - _startInertiaPitch) * curveValue)
          .clamp(-0.35, 0.35);

      widget.controller.setView(yaw: newYaw, pitch: newPitch);
    }
  }

  void _onScaleStart(ScaleStartDetails details) {
    if (!widget.enableGestures) return;
    _isInteracting = true;
    _inertiaAnimationController.stop();
    _lastFocalPoint = details.focalPoint;
    _lastScale = 1.0;
  }

  void _onScaleUpdate(ScaleUpdateDetails details, double panoWidth, double panoHeight) {
    if (!widget.enableGestures) return;

    final delta = details.focalPoint - _lastFocalPoint;
    _lastFocalPoint = details.focalPoint;

    // Apply exact 1:1 pan
    widget.controller.pan(delta.dx, delta.dy, panoWidth, panoHeight);

    // Zoom handling
    if (details.scale != 1.0) {
      final scaleDelta = details.scale / _lastScale;
      _lastScale = details.scale;
      widget.controller.zoomBy(scaleDelta);
    }
  }

  void _onScaleEnd(ScaleEndDetails details, double panoWidth, double panoHeight) {
    if (!widget.enableGestures) return;
    _isInteracting = false;

    final velocity = details.velocity.pixelsPerSecond;
    final speed = velocity.distance;

    // Smooth bounded glide on flick
    if (speed > 80 && panoWidth > 0) {
      final flingYaw = (velocity.dx / panoWidth) * 0.22;
      final flingPitch = -(velocity.dy / panoHeight) * 0.15;

      _startInertiaYaw = widget.controller.yaw;
      _targetInertiaYaw = _startInertiaYaw - flingYaw;

      _startInertiaPitch = widget.controller.pitch;
      _targetInertiaPitch = (_startInertiaPitch + flingPitch).clamp(-0.35, 0.35);

      _inertiaAnimationController.forward(from: 0.0);
    }
  }

  void _handlePointerSignal(PointerSignalEvent event) {
    if (!widget.enableGestures) return;
    if (event is PointerScrollEvent) {
      if (event.scrollDelta.dy < 0) {
        widget.controller.zoomBy(1.08);
      } else if (event.scrollDelta.dy > 0) {
        widget.controller.zoomBy(1 / 1.08);
      }
    }
  }

  void _handleKeyEvent(KeyEvent event) {
    if (!widget.enableGestures) return;
    if (event is KeyDownEvent || event is KeyRepeatEvent) {
      const stepYaw = 0.015;
      const stepPitch = 0.015;
      if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
        widget.controller.setView(yaw: widget.controller.yaw - stepYaw);
      } else if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
        widget.controller.setView(yaw: widget.controller.yaw + stepYaw);
      } else if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
        widget.controller.setView(pitch: widget.controller.pitch + stepPitch);
      } else if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
        widget.controller.setView(pitch: widget.controller.pitch - stepPitch);
      } else if (event.logicalKey == LogicalKeyboardKey.equal ||
          event.logicalKey == LogicalKeyboardKey.numpadAdd) {
        widget.controller.zoomIn();
      } else if (event.logicalKey == LogicalKeyboardKey.minus ||
          event.logicalKey == LogicalKeyboardKey.numpadSubtract) {
        widget.controller.zoomOut();
      } else if (event.logicalKey == LogicalKeyboardKey.space) {
        widget.controller.toggleAutoRotate();
      }
    }
  }

  bool get isAsset => widget.panoramaImageUrl.startsWith('assets/');

  Widget _buildPanoTile(double panoWidth, double panoHeight) {
    if (isAsset) {
      return Image.asset(
        widget.panoramaImageUrl,
        width: panoWidth,
        height: panoHeight,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.high,
        errorBuilder: (context, error, stackTrace) =>
            _buildPanoFallback(panoWidth, panoHeight),
      );
    } else {
      return Image.network(
        widget.panoramaImageUrl,
        width: panoWidth,
        height: panoHeight,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.high,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return Container(
            width: panoWidth,
            height: panoHeight,
            color: AppTheme.darkMidnight,
            child: const Center(
              child: CircularProgressIndicator(
                color: AppTheme.secondaryContainer,
              ),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) =>
            _buildPanoFallback(panoWidth, panoHeight),
      );
    }
  }

  Widget _buildPanoFallback(double panoWidth, double panoHeight) {
    return Container(
      width: panoWidth,
      height: panoHeight,
      color: AppTheme.darkMidnight,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.image_not_supported_rounded,
              color: Colors.white54,
              size: 40,
            ),
            const SizedBox(height: 8),
            Text(
              'Panoramic Space',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.7),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;

        final currentZoom = widget.controller.zoom;
        // Effective panoramic image width stretched across 360 projection
        final panoWidth = width * 3.6 * currentZoom;
        final panoHeight = height * 1.5 * currentZoom;

        // Effective yaw including optional stereoscopic eye offset
        final effectiveYaw = (widget.controller.yaw + widget.eyeStereoOffset) % 1.0;
        final effectivePitch = widget.controller.pitch;

        // Origin of equirectangular [0.0..1.0] when camera center is at width / 2
        final originX = (width / 2) - (effectiveYaw * panoWidth);
        // Normalize starting tile left so it wraps seamlessly in [-panoWidth, 0.0]
        final baseLeft = (originX % panoWidth) - panoWidth;
        final offsetY =
            ((height - panoHeight) / 2) + (effectivePitch * height * 1.8);

        return KeyboardListener(
          focusNode: _focusNode,
          autofocus: widget.enableGestures,
          onKeyEvent: _handleKeyEvent,
          child: Listener(
            onPointerSignal: _handlePointerSignal,
            child: GestureDetector(
              onScaleStart: _onScaleStart,
              onScaleUpdate: (details) => _onScaleUpdate(details, panoWidth, panoHeight),
              onScaleEnd: (details) => _onScaleEnd(details, panoWidth, panoHeight),
              behavior: HitTestBehavior.opaque,
              child: Stack(
                clipBehavior: Clip.hardEdge,
                children: [
                  // 4 Seamless Consecutive Panorama Tiles Covering 360° Infinite Horizontal Wrap
                  Positioned(
                    left: baseLeft,
                    top: offsetY,
                    width: panoWidth * 4,
                    height: panoHeight,
                    child: Row(
                      children: [
                        _buildPanoTile(panoWidth, panoHeight),
                        _buildPanoTile(panoWidth, panoHeight),
                        _buildPanoTile(panoWidth, panoHeight),
                        _buildPanoTile(panoWidth, panoHeight),
                      ],
                    ),
                  ),

                  // Soft vignette overlay for cinematic depth
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: RadialGradient(
                            center: Alignment.center,
                            radius: 1.1,
                            colors: [
                              Colors.transparent,
                              Colors.black.withValues(alpha: 0.28),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Interactive Pulsing Hotspots Layer
                  ...widget.hotspots.map((hotspot) {
                    // Angular difference from camera yaw in [-0.5, 0.5]
                    double diffX = (hotspot.xPercent - effectiveYaw) % 1.0;
                    if (diffX > 0.5) diffX -= 1.0;
                    if (diffX < -0.5) diffX += 1.0;

                    final screenX = (width / 2) + (diffX * panoWidth);
                    final screenY = (height / 2) +
                        ((hotspot.yPercent - 0.5) * panoHeight) +
                        (effectivePitch * height * 1.8);

                    // Cull if out of viewport bounds
                    if (screenX < -100 ||
                        screenX > width + 100 ||
                        screenY < -100 ||
                        screenY > height + 100) {
                      return const SizedBox.shrink();
                    }

                    return Positioned(
                      left: screenX - 28,
                      top: screenY - 28,
                      child: _buildHotspotMarker(hotspot),
                    );
                  }),

                  // VR Center Crosshair Reticle
                  if (widget.showReticle)
                    Center(
                      child: IgnorePointer(
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withValues(alpha: 0.9),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.6),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHotspotMarker(Hotspot hotspot) {
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        final progress = _pulseController.value;
        final isInfo = hotspot.type == HotspotType.info;
        final accentColor = isInfo
            ? AppTheme.primaryContainer
            : AppTheme.secondaryContainer;

        return GestureDetector(
          onTap: () => widget.onHotspotTap(hotspot),
          behavior: HitTestBehavior.opaque,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  // Outer Pulsing Glow Wave
                  Container(
                    width: 50 + (progress * 18),
                    height: 50 + (progress * 18),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: accentColor.withValues(
                        alpha: (1.0 - progress) * 0.35,
                      ),
                    ),
                  ),

                  // Core Glowing Hotspot Beacon
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isInfo ? AppTheme.primary : Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: accentColor.withValues(alpha: 0.7),
                          blurRadius: 14,
                          spreadRadius: 1.5,
                        ),
                      ],
                      border: Border.all(
                        color: Colors.white,
                        width: 2.2,
                      ),
                    ),
                    child: Icon(
                      isInfo
                          ? Icons.info_outline_rounded
                          : Icons.arrow_upward_rounded,
                      color: isInfo ? Colors.white : AppTheme.darkMidnight,
                      size: 18,
                    ),
                  ),
                ],
              ),

              // Waypoint navigation label pill or info tag
              if (!isInfo) ...[
                const SizedBox(height: 5),
                GlassContainer(
                  borderRadius: 18,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  backgroundColor: AppTheme.darkMidnight.withValues(
                    alpha: 0.75,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        hotspot.label,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.2,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.arrow_forward_ios_rounded,
                        color: Colors.white,
                        size: 9,
                      ),
                    ],
                  ),
                ),
              ] else ...[
                const SizedBox(height: 3),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2.5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.65),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.2),
                      width: 0.8,
                    ),
                  ),
                  child: Text(
                    hotspot.label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
