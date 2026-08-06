import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:test_360/data/mock_spaces.dart';
import 'package:test_360/screens/home_screen.dart';
import 'package:test_360/screens/panorama_viewer_screen.dart';
import 'package:test_360/theme/app_theme.dart';

void main() {
  group('360 Virtual Tour & Panorama Viewer Tests', () {
    testWidgets(
      'Home Screen: renders headers, categories, search, and space cards',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: const HomeScreen(),
          ),
        );
        await tester.pump();

        // Verify Header and Search
        expect(find.text('Explore 360 Spaces'), findsOneWidget);
        expect(find.text('Search spaces, villas, museums...'), findsOneWidget);

        // Verify Category Chips
        expect(find.text('All'), findsOneWidget);
        expect(find.text('Luxury Villas'), findsWidgets);
        expect(find.text('Museums'), findsOneWidget);
        expect(find.text('Nature'), findsOneWidget);

        // Verify Initial Spaces List
        expect(find.text('Sunset Luxury Villa'), findsOneWidget);
        expect(find.text('Grand Louvre Museum'), findsOneWidget);

        // Filter by category: Luxury Villas
        await tester.tap(find.text('Luxury Villas').first);
        await tester.pump();
        expect(find.text('Sunset Luxury Villa'), findsOneWidget);
        expect(find.text('Grand Louvre Museum'), findsNothing);

        // Filter by category: Museums
        await tester.tap(find.text('Museums'));
        await tester.pump();
        expect(find.text('Grand Louvre Museum'), findsOneWidget);
        expect(find.text('Sunset Luxury Villa'), findsNothing);

        // Filter back to All
        await tester.tap(find.text('All'));
        await tester.pump();
        expect(find.text('Sunset Luxury Villa'), findsOneWidget);
      },
    );

    testWidgets(
      'Panorama Viewer: displays room header, VR toggle, and product modal',
      (WidgetTester tester) async {
        final space = MockData.getSpaces().first;

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: PanoramaViewerScreen(space: space),
          ),
        );
        await tester.pump();

        // Verify Top Navigation Bar and Room Title
        expect(find.text('Sunset Luxury Villa • Living Room'), findsOneWidget);
        expect(find.byIcon(Icons.arrow_back_ios_new_rounded), findsOneWidget);
        expect(find.byIcon(Icons.vrpano_outlined), findsOneWidget);

        // Verify Center Gesture Hint
        expect(find.text('Swipe to rotate 360°'), findsOneWidget);

        // Verify Product Info Glass Modal
        expect(find.text('Italian Sofa'), findsWidgets);
        expect(find.text('\$4,200'), findsOneWidget);
        expect(find.text('View Specs'), findsOneWidget);

        // Verify Bottom Room Switcher
        expect(find.text('Living Room'), findsWidgets);
        expect(find.text('Dining'), findsOneWidget);
        expect(find.text('Master Suite'), findsOneWidget);
        expect(find.text('Ocean Pool'), findsOneWidget);

        // Toggle VR Mode
        await tester.tap(find.byIcon(Icons.vrpano_outlined));
        await tester.pump();
        expect(find.text('VR Mode Enabled'), findsOneWidget);

        // Drain hint timer
        await tester.pump(const Duration(seconds: 7));
      },
    );

    testWidgets(
      'Panorama Viewer: switch rooms updates active room title',
      (WidgetTester tester) async {
        final space = MockData.getSpaces().first;

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: PanoramaViewerScreen(space: space),
          ),
        );
        await tester.pump();

        // Tap Dining in room switcher
        await tester.tap(find.text('Dining'));
        await tester.pump(const Duration(milliseconds: 500));

        // Verify updated room title
        expect(find.text('Sunset Luxury Villa • Dining'), findsOneWidget);

        // Tap Ocean Pool
        await tester.tap(find.text('Ocean Pool'));
        await tester.pump(const Duration(milliseconds: 500));

        // Verify updated room title
        expect(
          find.text('Sunset Luxury Villa • Ocean Pool'),
          findsOneWidget,
        );

        // Drain hint timer
        await tester.pump(const Duration(seconds: 7));
      },
    );
  });
}
