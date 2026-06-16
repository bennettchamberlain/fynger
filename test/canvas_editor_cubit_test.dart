import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fynger/features/canvas_editor/models/canvas_element.dart';
import 'package:fynger/features/canvas_editor/presentation/canvas_editor_cubit.dart';

void main() {
  group('CanvasEditorCubit', () {
    late CanvasEditorCubit cubit;

    setUp(() => cubit = CanvasEditorCubit());
    tearDown(() => cubit.close());

    test('starts empty in move mode', () {
      expect(cubit.state.elements, isEmpty);
      expect(cubit.state.strokes, isEmpty);
      expect(cubit.state.tool, CanvasTool.move);
      expect(cubit.isEmpty, isTrue);
    });

    test('addText appends a selected TextElement with unique id', () {
      cubit.addText('hello');
      cubit.addText('world');
      expect(cubit.state.elements.length, 2);
      expect(cubit.state.elements.every((e) => e is TextElement), isTrue);
      final ids = cubit.state.elements.map((e) => e.id).toSet();
      expect(ids.length, 2, reason: 'ids must be unique');
      expect(cubit.state.selectedId, cubit.state.elements.last.id);
    });

    test('replaceElement updates in place preserving order', () {
      cubit.addText('a');
      cubit.addEmoji('🔥');
      final first = cubit.state.elements.first as TextElement;
      cubit.replaceElement(first.copyWith(center: const Offset(10, 20)));
      expect(cubit.state.elements.length, 2);
      expect(cubit.state.elements.first.center, const Offset(10, 20));
      expect(cubit.state.elements.first.id, first.id);
    });

    test('removeElement drops the element and clears matching selection', () {
      cubit.addText('a');
      final id = cubit.state.elements.first.id;
      cubit.removeElement(id);
      expect(cubit.state.elements, isEmpty);
      expect(cubit.state.selectedId, isNull);
    });

    test('bringToFront raises z-index above others', () {
      cubit.addText('a');
      cubit.addText('b');
      final firstId = cubit.state.elements.first.id;
      cubit.bringToFront(firstId);
      final raised =
          cubit.state.elements.firstWhere((e) => e.id == firstId);
      final other =
          cubit.state.elements.firstWhere((e) => e.id != firstId);
      expect(raised.zIndex, greaterThan(other.zIndex));
    });

    test('undo removes top element before strokes', () {
      cubit.setTool(CanvasTool.draw);
      cubit.beginStroke(const Offset(0, 0));
      cubit.setTool(CanvasTool.move);
      cubit.addText('a');
      expect(cubit.state.elements.length, 1);
      expect(cubit.state.strokes.length, 1);

      cubit.undo(); // removes the text element
      expect(cubit.state.elements, isEmpty);
      expect(cubit.state.strokes.length, 1);

      cubit.undo(); // now removes the stroke
      expect(cubit.state.strokes, isEmpty);
      expect(cubit.isEmpty, isTrue);
    });

    test('extendStroke appends points to the active stroke', () {
      cubit.setTool(CanvasTool.draw);
      cubit.beginStroke(const Offset(0, 0));
      cubit.extendStroke(const Offset(5, 5));
      cubit.extendStroke(const Offset(10, 10));
      expect(cubit.state.strokes.length, 1);
      expect(cubit.state.strokes.first.points.length, 3);
    });

    test('addPhoto stores bytes as a PhotoElement', () {
      cubit.addPhoto(Uint8List.fromList([1, 2, 3, 4]));
      expect(cubit.state.elements.single, isA<PhotoElement>());
    });

    test('pen color and width are configurable', () {
      cubit.setPenColor(Colors.red);
      cubit.setPenWidth(12);
      cubit.beginStroke(const Offset(1, 1));
      expect(cubit.state.strokes.first.color, Colors.red);
      expect(cubit.state.strokes.first.width, 12);
    });
  });
}
