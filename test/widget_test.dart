import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:electro_design/main.dart';
import 'package:electro_design/features/editor/widgets/grid_painter.dart';

void main() {
  testWidgets('ElectroDesign opens editor', (tester) async {
    await tester.pumpWidget(const ElectroDesignApp());
    expect(find.text('ElectroDesign'), findsOneWidget);
    expect(find.text('Mon schéma'), findsOneWidget);
  });

  testWidgets('a placed component can be dragged on the grid', (tester) async {
    await tester.pumpWidget(const ElectroDesignApp());

    final grid = find.byWidgetPredicate(
      (widget) => widget is CustomPaint && widget.painter is GridPainter,
    );
    expect(grid, findsOneWidget);

    final gridRect = tester.getRect(grid);
    final start = gridRect.topLeft + const Offset(120, 80);
    await tester.tapAt(start);
    await tester.pumpAndSettle();

    final beforePainter = tester.widget<CustomPaint>(grid).painter as GridPainter;
    expect(beforePainter.items, hasLength(1));
    final beforePosition = beforePainter.items.single.position;
    final componentId = beforePainter.items.single.id;

    await tester.dragFrom(start, const Offset(72, 48));
    await tester.pumpAndSettle();

    final afterPainter = tester.widget<CustomPaint>(grid).painter as GridPainter;
    expect(afterPainter.items, hasLength(1));
    expect(afterPainter.items.single.position, isNot(beforePosition));
    expect(afterPainter.items.single.id, componentId);
  });
}
