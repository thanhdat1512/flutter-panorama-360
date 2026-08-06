import 'package:flutter/material.dart';
import '../models/space_model.dart';

class MockData {
  static List<SpaceLocation> getSpaces() {
    return [
      SpaceLocation(
        id: 'villa_sunset',
        title: 'Sunset Luxury Villa',
        location: 'Malibu, CA',
        category: 'Luxury Villas',
        thumbnail: 'assets/images/thumb_villa.jpg',
        badge: '360°',
        badgeIcon: Icons.threesixty_rounded,
        rating: 4.98,
        viewCount: 28400,
        isFavorite: true,
        rooms: [
          Room(
            id: 'living_room',
            name: 'Living Room',
            panoramaImageUrl: 'assets/images/pano_villa.jpg',
            initialYaw: 0.33,
            hotspots: [
              Hotspot(
                id: 'hotspot_sofa',
                type: HotspotType.info,
                xPercent: 0.33,
                yPercent: 0.60,
                label: 'Italian Sofa',
                productInfo: ProductInfo(
                  title: 'Italian Sofa',
                  price: '\$4,200',
                  description:
                      'Handcrafted premium leather 3-seater with brushed steel accents.',
                  imageUrl: 'assets/images/product_sofa.jpg',
                  specs: {
                    'Material': 'Full-grain Italian Leather',
                    'Frame': 'Kiln-dried Hardwood & Steel',
                    'Dimensions': '92" W x 38" D x 32" H',
                    'Color': 'Tuscan Cognac',
                  },
                ),
              ),
              Hotspot(
                id: 'hotspot_to_dining',
                type: HotspotType.navigation,
                xPercent: 0.75,
                yPercent: 0.66,
                label: 'To Dining Terrace',
                targetRoomId: 'dining_terrace',
              ),
            ],
          ),
          Room(
            id: 'dining_terrace',
            name: 'Dining',
            panoramaImageUrl:
                'https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=2600&q=85',
            initialYaw: 0.5,
            hotspots: [
              Hotspot(
                id: 'hotspot_dining_table',
                type: HotspotType.info,
                xPercent: 0.55,
                yPercent: 0.65,
                label: 'Marble Dining Table',
                productInfo: ProductInfo(
                  title: 'Calacatta Marble Table',
                  price: '\$5,800',
                  description:
                      'Custom 8-seater dining table with solid Calacatta gold marble top and brass pedestal base.',
                  imageUrl:
                      'https://images.unsplash.com/photo-1617806118233-18e1de247200?auto=format&fit=crop&w=600&q=80',
                ),
              ),
              Hotspot(
                id: 'hotspot_back_living',
                type: HotspotType.navigation,
                xPercent: 0.15,
                yPercent: 0.50,
                label: 'Back to Living Room',
                targetRoomId: 'living_room',
              ),
              Hotspot(
                id: 'hotspot_to_pool',
                type: HotspotType.navigation,
                xPercent: 0.85,
                yPercent: 0.55,
                label: 'To Ocean Pool',
                targetRoomId: 'ocean_pool',
              ),
            ],
          ),
          Room(
            id: 'master_suite',
            name: 'Master Suite',
            panoramaImageUrl:
                'https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=2600&q=85',
            hotspots: [
              Hotspot(
                id: 'hotspot_back_living2',
                type: HotspotType.navigation,
                xPercent: 0.20,
                yPercent: 0.52,
                label: 'To Living Room',
                targetRoomId: 'living_room',
              ),
            ],
          ),
          Room(
            id: 'ocean_pool',
            name: 'Ocean Pool',
            panoramaImageUrl:
                'https://images.unsplash.com/photo-1580587771525-78b9dba3b914?auto=format&fit=crop&w=2600&q=85',
            hotspots: [
              Hotspot(
                id: 'hotspot_back_dining',
                type: HotspotType.navigation,
                xPercent: 0.30,
                yPercent: 0.50,
                label: 'To Dining Area',
                targetRoomId: 'dining_terrace',
              ),
            ],
          ),
        ],
      ),
      SpaceLocation(
        id: 'louvre_museum',
        title: 'Grand National Museum',
        location: 'Paris, France',
        category: 'Museums',
        thumbnail: 'assets/images/thumb_museum.jpg',
        badge: 'Tour',
        badgeIcon: Icons.museum_outlined,
        rating: 4.95,
        viewCount: 45200,
        isFavorite: false,
        rooms: [
          Room(
            id: 'museum_hall',
            name: 'Grand Gallery',
            panoramaImageUrl: 'assets/images/pano_museum.jpg',
            initialYaw: 0.5,
            hotspots: [
              Hotspot(
                id: 'hotspot_sculpture',
                type: HotspotType.info,
                xPercent: 0.50,
                yPercent: 0.55,
                label: 'Classical Marble Statue',
                productInfo: ProductInfo(
                  title: 'Winged Victory Artefact',
                  price: 'Historical Exhibit',
                  description:
                      'Hellenistic sculpture of Nike, dating back to early 2nd century BC.',
                  imageUrl:
                      'https://images.unsplash.com/photo-1544816155-12df9643f363?auto=format&fit=crop&w=600&q=80',
                ),
              ),
            ],
          ),
        ],
      ),
      SpaceLocation(
        id: 'redwood_trail',
        title: 'Redwood Nature Trail',
        location: 'California, USA',
        category: 'Nature',
        thumbnail: 'assets/images/thumb_nature.jpg',
        badge: 'Nature',
        badgeIcon: Icons.forest_outlined,
        rating: 4.88,
        viewCount: 19800,
        isFavorite: true,
        rooms: [
          Room(
            id: 'forest_trail',
            name: 'Ancient Grove',
            panoramaImageUrl: 'assets/images/pano_nature.jpg',
            initialYaw: 0.4,
            hotspots: [],
          ),
        ],
      ),
      SpaceLocation(
        id: 'shibuya_night',
        title: 'Shibuya Crossing at Night',
        location: 'Tokyo, Japan',
        category: 'City',
        thumbnail: 'assets/images/thumb_city.jpg',
        badge: 'Urban',
        badgeIcon: Icons.location_city_outlined,
        rating: 4.92,
        viewCount: 37400,
        isFavorite: false,
        rooms: [
          Room(
            id: 'shibuya_center',
            name: 'Crossing Overlook',
            panoramaImageUrl: 'assets/images/pano_city.jpg',
            initialYaw: 0.6,
            hotspots: [],
          ),
        ],
      ),
    ];
  }

  static const List<String> categories = [
    'All',
    'Luxury Villas',
    'Museums',
    'Nature',
    'City',
  ];
}
