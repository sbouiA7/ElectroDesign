import 'dart:ui' show Canvas, PictureRecorder, Size;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:electro_design/main.dart';
import 'package:electro_design/domain/models/electrical_part.dart';
import 'package:electro_design/domain/models/electrical_terminal.dart';
import 'package:electro_design/domain/models/project_document.dart';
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
    final start = Offset(gridRect.left + 120, gridRect.center.dy);
    await tester.tapAt(start);
    await tester.pumpAndSettle();

    final beforePainter = tester.widget<CustomPaint>(grid).painter as GridPainter;
    expect(beforePainter.items, hasLength(1));
    final beforePosition = beforePainter.items.single.position;
    final componentId = beforePainter.items.single.id;

    await tester.dragFrom(start, const Offset(72, 24));
    await tester.pumpAndSettle();

    final afterPainter = tester.widget<CustomPaint>(grid).painter as GridPainter;
    expect(afterPainter.items, hasLength(1));
    expect(afterPainter.items.single.position, isNot(beforePosition));
    expect(afterPainter.items.single.id, componentId);
  });

  test('moving a component preserves its connected terminal identities and wire', () {
    const sourceTerminal = ElectricalTerminal(
      id: 'source-L',
      label: 'L',
      x: 1,
      y: 0.5,
    );
    const destinationTerminal = ElectricalTerminal(
      id: 'destination-1',
      label: '1',
      x: 0,
      y: 0.5,
    );
    const sourcePart = Part(
      'Source',
      'Test',
      'S',
      'Source test',
      terminals: [sourceTerminal],
    );
    const destinationPart = Part(
      'Destination',
      'Test',
      'D',
      'Destination test',
      terminals: [destinationTerminal],
    );
    final source = PlacedPart(
      sourcePart,
      const Offset(120, 120),
      id: 'component-source',
    );
    final destination = PlacedPart(
      destinationPart,
      const Offset(300, 120),
      id: 'component-destination',
    );
    const connection = ProjectConnection(
      id: 'wire-1',
      fromComponentId: 'component-source',
      fromTerminal: 'source-L',
      toComponentId: 'component-destination',
      toTerminal: 'destination-1',
    );

    final movedSource = source.copyWith(position: const Offset(168, 144));
    final painter = GridPainter(
      [movedSource, destination],
      null,
      connections: const [connection],
    );

    expect(movedSource.id, source.id);
    expect(movedSource.position, const Offset(168, 144));
    expect(painter.connections, hasLength(1));
    final preservedWire = painter.connections.single;
    expect(preservedWire.fromComponentId, source.id);
    expect(preservedWire.fromTerminal, sourceTerminal.id);
    expect(preservedWire.toComponentId, destination.id);
    expect(preservedWire.toTerminal, destinationTerminal.id);
    expect(
      painter.items.first.part.terminals.map((terminal) => terminal.id),
      contains(sourceTerminal.id),
    );
    expect(
      painter.items.last.part.terminals.map((terminal) => terminal.id),
      contains(destinationTerminal.id),
    );

    // Exercise the real painter: both terminal references resolve, so the
    // connection path and its endpoint markers are drawn after the move.
    final recorder = PictureRecorder();
    painter.paint(Canvas(recorder), const Size(500, 300));
    recorder.endRecording().dispose();
  });
}
