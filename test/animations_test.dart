import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motion_lab/demos/animated_list_demo.dart';
import 'package:motion_lab/demos/custom_demo.dart';
import 'package:motion_lab/demos/explicit_demo.dart';
import 'package:motion_lab/demos/hero_demo.dart';
import 'package:motion_lab/demos/implicit_demo.dart';
import 'package:motion_lab/demos/shopping_list_demo.dart';
import 'package:motion_lab/demos/staggered_demo.dart';
import 'package:motion_lab/main.dart';
import 'package:motion_lab/widgets/ring_painter.dart';
import 'package:motion_lab/widgets/wave_painter.dart';

Widget _app(Widget home) => MaterialApp(home: home);

void main() {
  group('Part 2 · implicit and tween', () {
    testWidgets('box grows from 100 to 220 after a tap', (tester) async {
      await tester.pumpWidget(_app(const ImplicitDemo()));
      final box = find.byKey(const Key('implicit-box'));
      expect(tester.getSize(box).width, 100);

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      final mid = tester.getSize(box).width;
      expect(mid, greaterThan(100));
      expect(mid, lessThan(220));

      await tester.pumpAndSettle();
      expect(tester.getSize(box).width, 220);
    });

    testWidgets('AnimatedOpacity reaches 1.0 after a tap', (tester) async {
      await tester.pumpWidget(_app(const ImplicitDemo()));
      final fade = find.descendant(
        of: find.byType(AnimatedOpacity),
        matching: find.byType(FadeTransition),
      );
      expect(tester.widget<FadeTransition>(fade).opacity.value, closeTo(0.2, 1e-9));

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      expect(tester.widget<FadeTransition>(fade).opacity.value, 1.0);
    });
  });

  group('Part 3 · explicit and staggered', () {
    testWidgets('Forward for one second shows 50 %', (tester) async {
      await tester.pumpWidget(_app(const ExplicitDemo()));
      await tester.tap(find.text('Forward'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('50 %'), findsOneWidget);
    });

    testWidgets('staggered box ends 200 wide', (tester) async {
      await tester.pumpWidget(_app(const StaggeredDemo()));
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byKey(const Key('stagger-box'))).width, 200);
    });
  });

  group('Part 4 · Hero and lists', () {
    testWidgets('AnimatedList adds Item 4, then removes it', (tester) async {
      await tester.pumpWidget(_app(const AnimatedListDemo()));
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.text('Item 4'), findsOneWidget);

      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.delete).first);
      await tester.pumpAndSettle();
      expect(find.text('Item 4'), findsNothing);
    });

    testWidgets('tapping the first Hero box opens box-0', (tester) async {
      await tester.pumpWidget(_app(const HeroDemo()));
      await tester.tap(find.byKey(const Key('box-0')));
      await tester.pumpAndSettle();
      expect(find.text('box-0'), findsOneWidget);
    });

    testWidgets('shopping list adds a typed item and updates the count', (tester) async {
      await tester.pumpWidget(_app(const ShoppingListDemo()));
      expect(find.text('4 items'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Coffee, 250 g');
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(find.text('Coffee'), findsOneWidget);
      expect(find.text('250 g'), findsOneWidget);
      expect(find.text('5 items'), findsOneWidget);
    });
  });

  group('Part 5 · custom painters', () {
    test('RingPainter repaints only when the sweep changes', () {
      expect(RingPainter(0.5).shouldRepaint(RingPainter(0.5)), isFalse);
      expect(RingPainter(0.5).shouldRepaint(RingPainter(0.75)), isTrue);
    });

    testWidgets('CustomDemo runs for one second with a WavePainter', (tester) async {
      await tester.pumpWidget(_app(const CustomDemo()));
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
      expect(
        find.byWidgetPredicate((w) => w is CustomPaint && w.painter is WavePainter),
        findsOneWidget,
      );
    });
  });

  testWidgets('home list opens a demo', (tester) async {
    await tester.pumpWidget(const MotionLabApp());
    expect(find.text('1 · Tween'), findsOneWidget);
    await tester.tap(find.text('4 · Implicit'));
    await tester.pumpAndSettle();
    expect(find.text('Implicit animations'), findsOneWidget);
  });
}