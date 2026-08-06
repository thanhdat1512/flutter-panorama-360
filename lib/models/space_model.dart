import 'package:flutter/material.dart';

enum HotspotType { info, navigation }

class ProductInfo {
  final String title;
  final String price;
  final String description;
  final String imageUrl;
  final Map<String, String>? specs;

  const ProductInfo({
    required this.title,
    required this.price,
    required this.description,
    required this.imageUrl,
    this.specs,
  });
}

class Hotspot {
  final String id;
  final HotspotType type;

  /// X position in percentage from 0.0 to 1.0 (relative to 360 panorama width)
  final double xPercent;

  /// Y position in percentage from 0.0 to 1.0 (relative to panorama height)
  final double yPercent;
  final String label;
  final ProductInfo? productInfo;
  final String? targetRoomId;

  const Hotspot({
    required this.id,
    required this.type,
    required this.xPercent,
    required this.yPercent,
    required this.label,
    this.productInfo,
    this.targetRoomId,
  });
}

class Room {
  final String id;
  final String name;
  final String panoramaImageUrl;
  final List<Hotspot> hotspots;
  final double initialYaw; // in percentage (0.0 to 1.0)

  const Room({
    required this.id,
    required this.name,
    required this.panoramaImageUrl,
    required this.hotspots,
    this.initialYaw = 0.0,
  });
}

class SpaceLocation {
  final String id;
  final String title;
  final String location;
  final String category;
  final String thumbnail;
  final String badge;
  final IconData? badgeIcon;
  final double rating;
  final int viewCount;
  final bool isFavorite;
  final List<Room> rooms;

  const SpaceLocation({
    required this.id,
    required this.title,
    required this.location,
    required this.category,
    required this.thumbnail,
    this.badge = '360°',
    this.badgeIcon,
    this.rating = 4.95,
    this.viewCount = 28400,
    this.isFavorite = false,
    required this.rooms,
  });

  SpaceLocation copyWith({bool? isFavorite}) {
    return SpaceLocation(
      id: id,
      title: title,
      location: location,
      category: category,
      thumbnail: thumbnail,
      badge: badge,
      badgeIcon: badgeIcon,
      rating: rating,
      viewCount: viewCount,
      isFavorite: isFavorite ?? this.isFavorite,
      rooms: rooms,
    );
  }
}
