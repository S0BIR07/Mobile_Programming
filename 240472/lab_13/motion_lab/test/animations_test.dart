import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motion_lab/demos/animated_list_demo.dart';
import 'package:motion_lab/demos/custom_demo.dart';
import 'package:motion_lab/demos/explicit_demo.dart';
import 'package:motion_lab/demos/hero_demo.dart';
import 'package:motion_lab/demos/implicit_demo.dart';
import 'package:motion_lab/demos/staggered_demo.dart';
import 'package:motion_lab/widgets/ring_painter.dart';
import 'package:motion_lab/widgets/wave_painter.dart';

void main() {
  // T7 - Test 1
  testWidgets('ImplicitDemo AnimatedContainer interpolates and settles at 220',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ImplicitDemo()));

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    final midSize = tester.getSize(find.byType(AnimatedContainer));
    expect(midSize.width, greaterThan(100));
    expect(midSize.width, lessThan(220));

    await tester.pumpAndSettle();
    final endSize = tester.getSize(find.byType(AnimatedContainer));
    expect(endSize.width, 220);
  });

  // T7 - Test 2
  testWidgets('ImplicitDemo AnimatedOpacity reaches opacity 1.0 after tap',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ImplicitDemo()));

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    final fade = tester.widget<FadeTransition>(find.byType(FadeTransition).first);
    expect(fade.opacity.value, 1.0);
  });

  // T11 - Test 3
  testWidgets('ExplicitDemo reaches 50 % after 1 second of 2s Forward',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ExplicitDemo()));

    await tester.tap(find.text('Forward'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('50 %'), findsOneWidget);
  });

  // T11 - Test 4
  testWidgets('StaggeredDemo container settles at width 200', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: StaggeredDemo()));

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    final container = tester.widget<Container>(find.byType(Container));
    expect(container.constraints?.maxWidth, 200);
  });

  // T15 - Test 5
  testWidgets('AnimatedListDemo adds Item 4 and removes it cleanly',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: AnimatedListDemo()));

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    expect(find.text('Item 4'), findsOneWidget);

    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.close).first);
    await tester.pumpAndSettle();
    expect(find.text('Item 4'), findsNothing);
  });

  // T15 - Test 6
  testWidgets('HeroDemo navigates to box-0 detail screen', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: HeroDemo()));

    await tester.tap(find.text('Box 0'));
    await tester.pumpAndSettle();

    expect(find.text('box-0'), findsOneWidget);
  });

  // T20 - Test 7
  test('RingPainter.shouldRepaint compares progress accurately', () {
    expect(RingPainter(0.5).shouldRepaint(RingPainter(0.5)), isFalse);
    expect(RingPainter(0.5).shouldRepaint(RingPainter(0.75)), isTrue);
  });

  // T20 - Test 8
  testWidgets('CustomDemo pumps for 1 second with WavePainter', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: CustomDemo()));
    await tester.pump(const Duration(seconds: 1));

    final paints = tester.widgetList<CustomPaint>(find.byType(CustomPaint));
    expect(paints.any((p) => p.painter is WavePainter), isTrue);
  });
}