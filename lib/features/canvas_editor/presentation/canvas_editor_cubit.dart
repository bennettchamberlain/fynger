import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fynger/features/canvas_editor/models/canvas_element.dart';

/// Which interactive tool is currently active on the canvas.
enum CanvasTool { move, draw }

class CanvasEditorState extends Equatable {
  const CanvasEditorState({
    this.elements = const [],
    this.strokes = const [],
    this.selectedId,
    this.tool = CanvasTool.move,
    this.penColor = const Color(0xFFD62976),
    this.penWidth = 6.0,
    this.nextZ = 1,
    this.counter = 0,
  });

  final List<CanvasElement> elements;
  final List<DrawnStroke> strokes;
  final String? selectedId;
  final CanvasTool tool;
  final Color penColor;
  final double penWidth;

  /// Monotonically increasing z-index handed to the next added element.
  final int nextZ;

  /// Monotonic id source, kept in state so it survives rebuilds deterministically.
  final int counter;

  bool get isDrawing => tool == CanvasTool.draw;

  CanvasEditorState copyWith({
    List<CanvasElement>? elements,
    List<DrawnStroke>? strokes,
    String? selectedId,
    bool clearSelection = false,
    CanvasTool? tool,
    Color? penColor,
    double? penWidth,
    int? nextZ,
    int? counter,
  }) {
    return CanvasEditorState(
      elements: elements ?? this.elements,
      strokes: strokes ?? this.strokes,
      selectedId: clearSelection ? null : selectedId ?? this.selectedId,
      tool: tool ?? this.tool,
      penColor: penColor ?? this.penColor,
      penWidth: penWidth ?? this.penWidth,
      nextZ: nextZ ?? this.nextZ,
      counter: counter ?? this.counter,
    );
  }

  @override
  List<Object?> get props => [
    elements,
    strokes,
    selectedId,
    tool,
    penColor,
    penWidth,
    nextZ,
    counter,
  ];
}

class CanvasEditorCubit extends Cubit<CanvasEditorState> {
  CanvasEditorCubit() : super(const CanvasEditorState());

  String _newId(String prefix) => '$prefix-${state.counter}';

  void addText(String text) {
    final id = _newId('text');
    final element = TextElement(
      id: id,
      center: const Offset(0, 0),
      text: text,
      zIndex: state.nextZ,
    );
    emit(
      state.copyWith(
        elements: [...state.elements, element],
        nextZ: state.nextZ + 1,
        counter: state.counter + 1,
        selectedId: id,
      ),
    );
  }

  void addEmoji(String emoji) {
    final id = _newId('sticker');
    final element = StickerElement(
      id: id,
      center: const Offset(0, 0),
      emoji: emoji,
      zIndex: state.nextZ,
    );
    emit(
      state.copyWith(
        elements: [...state.elements, element],
        nextZ: state.nextZ + 1,
        counter: state.counter + 1,
        selectedId: id,
      ),
    );
  }

  void addAssetSticker(String assetPath) {
    final id = _newId('sticker');
    final element = StickerElement(
      id: id,
      center: const Offset(0, 0),
      assetPath: assetPath,
      zIndex: state.nextZ,
    );
    emit(
      state.copyWith(
        elements: [...state.elements, element],
        nextZ: state.nextZ + 1,
        counter: state.counter + 1,
        selectedId: id,
      ),
    );
  }

  void addPhoto(Uint8List bytes) {
    final id = _newId('photo');
    final element = PhotoElement(
      id: id,
      center: const Offset(0, 0),
      bytes: bytes,
      zIndex: state.nextZ,
    );
    emit(
      state.copyWith(
        elements: [...state.elements, element],
        nextZ: state.nextZ + 1,
        counter: state.counter + 1,
        selectedId: id,
      ),
    );
  }

  /// Replace an element in place, preserving order.
  void replaceElement(CanvasElement updated) {
    final next = state.elements
        .map((e) => e.id == updated.id ? updated : e)
        .toList();
    emit(state.copyWith(elements: next));
  }

  void removeElement(String id) {
    final next = state.elements.where((e) => e.id != id).toList();
    emit(
      state.copyWith(
        elements: next,
        clearSelection: state.selectedId == id,
      ),
    );
  }

  /// Raise an element above all others so freshly-touched items sit on top.
  void bringToFront(String id) {
    final target = state.elements.where((e) => e.id == id).toList();
    if (target.isEmpty) return;
    replaceElement(target.first.copyWith(zIndex: state.nextZ));
    emit(state.copyWith(nextZ: state.nextZ + 1, selectedId: id));
  }

  void select(String? id) {
    if (id == null) {
      emit(state.copyWith(clearSelection: true));
    } else {
      emit(state.copyWith(selectedId: id));
    }
  }

  void setTool(CanvasTool tool) {
    emit(state.copyWith(tool: tool, clearSelection: true));
  }

  void setPenColor(Color color) => emit(state.copyWith(penColor: color));

  void setPenWidth(double width) => emit(state.copyWith(penWidth: width));

  void beginStroke(Offset point) {
    final stroke = DrawnStroke(
      points: [point],
      color: state.penColor,
      width: state.penWidth,
    );
    emit(state.copyWith(strokes: [...state.strokes, stroke]));
  }

  void extendStroke(Offset point) {
    if (state.strokes.isEmpty) {
      beginStroke(point);
      return;
    }
    final strokes = [...state.strokes];
    final last = strokes.removeLast();
    strokes.add(last.copyWith(points: [...last.points, point]));
    emit(state.copyWith(strokes: strokes));
  }

  /// Undo the most recent action: drop the top-most element or, if none, the
  /// last pen stroke.
  void undo() {
    if (state.elements.isNotEmpty) {
      final sorted = [...state.elements]
        ..sort((a, b) => a.zIndex.compareTo(b.zIndex));
      final topId = sorted.last.id;
      removeElement(topId);
      return;
    }
    if (state.strokes.isNotEmpty) {
      final strokes = [...state.strokes]..removeLast();
      emit(state.copyWith(strokes: strokes));
    }
  }

  bool get isEmpty => state.elements.isEmpty && state.strokes.isEmpty;
}
