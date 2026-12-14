import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motion_lab/demos/explicit_demo.dart';
import 'package:motion_lab/demos/implicit_demo.dart';
import 'package:motion_lab/demos/staggered_demo.dart';
import 'package:motion_lab/main.dart';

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

  testWidgets('home list opens a demo', (tester) async {
    await tester.pumpWidget(const MotionLabApp());
    expect(find.text('1 · Tween'), findsOneWidget);
    await tester.tap(find.text('4 · Implicit'));
    await tester.pumpAndSettle();
    expect(find.text('Implicit animations'), findsOneWidget);
  });
}