import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/space_model.dart';
import '../theme/app_theme.dart';
import '../widgets/app_image.dart';
import '../widgets/panorama_canvas.dart';

class PanoramaViewerScreen extends StatefulWidget {
  final SpaceLocation space;
  final String? initialRoomId;

  const PanoramaViewerScreen({
    super.key,
    required this.space,
    this.initialRoomId,
  });

  @override
  State<PanoramaViewerScreen> createState() => _PanoramaViewerScreenState();
}

class _PanoramaViewerScreenState extends State<PanoramaViewerScreen>
    with SingleTickerProviderStateMixin {
  late Room _currentRoom;
  ProductInfo? _selectedProduct;
  bool _showHint = true;
  bool _vrMode = false;

  late PanoramaViewController _panoramaController;

  @override
  void initState() {
    super.initState();
    if (widget.initialRoomId != null) {
      _currentRoom = widget.space.rooms.firstWhere(
        (r) => r.id == widget.initialRoomId,
        orElse: () => widget.space.rooms.first,
      );
    } else {
      _currentRoom = widget.space.rooms.first;
    }

    _panoramaController = PanoramaViewController(
      initialYaw: _currentRoom.initialYaw,
      autoRotate: false,
    );

    // Auto-dismiss gesture hint after 4 seconds
    Future.delayed(const Duration(seconds: 4), () {
      if (mounted) {
        setState(() {
          _showHint = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _panoramaController.dispose();
    super.dispose();
  }

  void _switchRoom(Room room) {
    if (_currentRoom.id == room.id) return;
    HapticFeedback.selectionClick();
    setState(() {
      _currentRoom = room;
      _selectedProduct = null;
    });
    _panoramaController.resetView(room.initialYaw);
  }

  void _handleHotspotTap(Hotspot hotspot) {
    HapticFeedback.lightImpact();
    if (hotspot.type == HotspotType.info && hotspot.productInfo != null) {
      setState(() {
        _selectedProduct = hotspot.productInfo;
      });
    } else if (hotspot.type == HotspotType.navigation &&
        hotspot.targetRoomId != null) {
      final target = widget.space.rooms.firstWhere(
        (r) => r.id == hotspot.targetRoomId,
        orElse: () => _currentRoom,
      );
      _switchRoom(target);
    }
  }

  void _shareSpace() {
    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('360 Tour Link for "${widget.space.title}" copied!'),
        backgroundColor: AppTheme.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _toggleVR() {
    HapticFeedback.lightImpact();
    setState(() {
      _vrMode = !_vrMode;
      _selectedProduct = null;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _vrMode
              ? 'VR Stereo Mode Enabled. Place into Cardboard/VR headset.'
              : 'Standard 360 Panorama Mode.',
        ),
        backgroundColor: AppTheme.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _toggleAutoRotate() {
    HapticFeedback.lightImpact();
    _panoramaController.toggleAutoRotate();
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // 360 Panorama Interactive Canvas (Standard or Split VR with Synchronized Controller)
          if (!_vrMode)
            Positioned.fill(
              child: PanoramaCanvas(
                key: ValueKey(_currentRoom.id),
                controller: _panoramaController,
                panoramaImageUrl: _currentRoom.panoramaImageUrl,
                hotspots: _currentRoom.hotspots,
                onHotspotTap: _handleHotspotTap,
              ),
            )
          else
            // Dual-Eye Synchronized Stereoscopic VR View
            Positioned.fill(
              child: Stack(
                children: [
                  Row(
                    children: [
                      // Left Eye View
                      Expanded(
                        child: ClipRRect(
                          child: PanoramaCanvas(
                            key: ValueKey('${_currentRoom.id}_left'),
                            controller: _panoramaController,
                            panoramaImageUrl: _currentRoom.panoramaImageUrl,
                            hotspots: _currentRoom.hotspots,
                            eyeStereoOffset: -0.0025,
                            showReticle: true,
                            onHotspotTap: _handleHotspotTap,
                          ),
                        ),
                      ),

                      // Center VR Splitter / Nose-bridge Divider
                      Container(
                        width: 4,
                        color: Colors.black,
                        child: Center(
                          child: Container(
                            width: 1,
                            color: Colors.white24,
                          ),
                        ),
                      ),

                      // Right Eye View
                      Expanded(
                        child: ClipRRect(
                          child: PanoramaCanvas(
                            key: ValueKey('${_currentRoom.id}_right'),
                            controller: _panoramaController,
                            panoramaImageUrl: _currentRoom.panoramaImageUrl,
                            hotspots: _currentRoom.hotspots,
                            eyeStereoOffset: 0.0025,
                            showReticle: true,
                            onHotspotTap: _handleHotspotTap,
                          ),
                        ),
                      ),
                    ],
                  ),

                  // Floating Exit VR Banner at Top Center
                  Positioned(
                    top: topPadding + 14,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(30),
                          onTap: _toggleVR,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.75),
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.3),
                                width: 1,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.4),
                                  blurRadius: 15,
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: const [
                                Icon(
                                  Icons.close_rounded,
                                  color: Colors.white,
                                  size: 18,
                                ),
                                SizedBox(width: 6),
                                Text(
                                  'Exit VR Mode',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // Standard Mode UI Overlays (Only shown when not in VR Mode)
          if (!_vrMode) ...[
            // Top Floating Navigation Bar
            Positioned(
              top: topPadding + 10,
              left: 16,
              right: 16,
              child: _buildTopBar(),
            ),

            // Top Gesture Hint Banner
            if (_showHint)
              Positioned(
                top: topPadding + 74,
                left: 0,
                right: 0,
                child: Center(
                  child: _buildGestureHint(),
                ),
              ),

            // Floating Quick Controls Toolset (Right Side)
            Positioned(
              right: 16,
              top: topPadding + 76,
              child: _buildFloatingControls(),
            ),

            // Modal Card: Product Info (e.g. Italian Sofa)
            if (_selectedProduct != null)
              Positioned(
                bottom: widget.space.rooms.length > 1 ? 96 : 32,
                left: 16,
                right: 16,
                child: _buildProductModal(_selectedProduct!),
              ),

            // Bottom Floating Room Selector (when multiple rooms exist)
            if (widget.space.rooms.length > 1 && _selectedProduct == null)
              Positioned(
                bottom: bottomPadding + 16,
                left: 16,
                right: 16,
                child: _buildRoomSwitcher(),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(30),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.88),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.4),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.15),
                blurRadius: 20,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              // Back Button
              Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppTheme.surfaceContainerLow,
                    ),
                    child: const Icon(
                      Icons.arrow_back_rounded,
                      color: AppTheme.onSurface,
                      size: 20,
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 10),

              // Title & Room Name
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.space.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.onSurface,
                      ),
                    ),
                    Row(
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppTheme.primary,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          _currentRoom.name,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // VR Mode Toggle Button
              IconButton(
                padding: const EdgeInsets.all(6),
                constraints: const BoxConstraints(),
                icon: const Icon(
                  Icons.view_in_ar_rounded,
                  color: AppTheme.primary,
                  size: 22,
                ),
                onPressed: _toggleVR,
                tooltip: 'Enter VR Stereo Mode',
              ),

              const SizedBox(width: 4),

              // Share Button
              IconButton(
                padding: const EdgeInsets.all(6),
                constraints: const BoxConstraints(),
                icon: const Icon(
                  Icons.share_outlined,
                  color: AppTheme.onSurfaceVariant,
                  size: 20,
                ),
                onPressed: _shareSpace,
                tooltip: 'Share Tour',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFloatingControls() {
    return ListenableBuilder(
      listenable: _panoramaController,
      builder: (context, child) {
        final isAutoRotating = _panoramaController.isAutoRotating;

        return ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.2),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.25),
                    blurRadius: 15,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Zoom In Button
                  IconButton(
                    padding: const EdgeInsets.all(6),
                    constraints: const BoxConstraints(),
                    icon: const Icon(Icons.add_rounded, color: Colors.white, size: 20),
                    onPressed: () => _panoramaController.zoomIn(),
                    tooltip: 'Zoom In (+)',
                  ),

                  const SizedBox(height: 4),

                  // Zoom Out Button
                  IconButton(
                    padding: const EdgeInsets.all(6),
                    constraints: const BoxConstraints(),
                    icon: const Icon(Icons.remove_rounded, color: Colors.white, size: 20),
                    onPressed: () => _panoramaController.zoomOut(),
                    tooltip: 'Zoom Out (-)',
                  ),

                  const Divider(color: Colors.white24, height: 12, thickness: 0.8),

                  // Auto Rotate Toggle
                  IconButton(
                    padding: const EdgeInsets.all(6),
                    constraints: const BoxConstraints(),
                    icon: Icon(
                      isAutoRotating ? Icons.sync_rounded : Icons.sync_disabled_rounded,
                      color: isAutoRotating ? AppTheme.secondaryContainer : Colors.white,
                      size: 20,
                    ),
                    onPressed: _toggleAutoRotate,
                    tooltip: 'Auto Rotate 360',
                  ),

                  const SizedBox(height: 4),

                  // Reset Camera View Button
                  IconButton(
                    padding: const EdgeInsets.all(6),
                    constraints: const BoxConstraints(),
                    icon: const Icon(Icons.center_focus_strong_rounded, color: Colors.white, size: 18),
                    onPressed: () {
                      HapticFeedback.selectionClick();
                      _panoramaController.resetView(_currentRoom.initialYaw);
                    },
                    tooltip: 'Reset View',
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildGestureHint() {
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 300),
      opacity: _showHint ? 1.0 : 0.0,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.25),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.swipe_rounded,
                  color: Colors.white,
                  size: 16,
                ),
                const SizedBox(width: 8),
                const Text(
                  'Drag to explore 360° • Scroll / Pinch to zoom',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.2,
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () => setState(() => _showHint = false),
                  child: const Icon(
                    Icons.close_rounded,
                    color: Colors.white70,
                    size: 16,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProductModal(ProductInfo product) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 25, sigmaY: 25),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.94),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.5),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.25),
                blurRadius: 30,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Product Image with Close Button
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: SizedBox(
                      height: 160,
                      width: double.infinity,
                      child: AppImage(
                        imagePath: product.imageUrl,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedProduct = null;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.black.withValues(alpha: 0.55),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.3),
                            width: 1,
                          ),
                        ),
                        child: const Icon(
                          Icons.close_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Title and Price Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      product.title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.onSurface,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryFixed,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      product.price,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primary,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 6),

              // Description
              Text(
                product.description,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppTheme.onSurfaceVariant,
                  height: 1.4,
                ),
              ),

              // Specs List if available
              if (product.specs != null) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 12,
                  runSpacing: 6,
                  children: product.specs!.entries.map((entry) {
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${entry.key}: ',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.onSurfaceVariant,
                          ),
                        ),
                        Text(
                          entry.value,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: AppTheme.onSurface,
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRoomSwitcher() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(30),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.88),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.3),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.15),
                blurRadius: 20,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: widget.space.rooms.map((room) {
                final isSelected = _currentRoom.id == room.id;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: GestureDetector(
                    onTap: () => _switchRoom(room),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppTheme.primary
                            : AppTheme.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: AppTheme.primary.withValues(alpha: 0.35),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ]
                            : null,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.meeting_room_outlined,
                            size: 14,
                            color: isSelected
                                ? Colors.white
                                : AppTheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            room.name,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: isSelected
                                  ? Colors.white
                                  : AppTheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }
}
