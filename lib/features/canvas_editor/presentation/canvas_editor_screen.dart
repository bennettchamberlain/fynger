import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fynger/features/canvas_editor/models/canvas_element.dart';
import 'package:fynger/features/canvas_editor/presentation/canvas_editor_cubit.dart';
import 'package:fynger/features/canvas_editor/presentation/widgets/editable_element.dart';
import 'package:fynger/features/canvas_editor/presentation/widgets/pen_painter.dart';
import 'package:fynger/features/canvas_editor/presentation/widgets/sticker_picker.dart';
import 'package:fynger/features/canvas_editor/presentation/widgets/text_entry_overlay.dart';
import 'package:fynger/features/canvas_editor/util/canvas_capture.dart';
import 'package:image_picker/image_picker.dart';

/// Instagram-Stories-style canvas editor. Receives a picked base image
/// ([File] on mobile, [XFile] on web — same `dynamic` shape the rest of the
/// app passes around) and, on Done, flattens everything to a PNG and returns
/// it (as `File`/`XFile`) via [Navigator.pop] for the existing upload pipeline.
class CanvasEditorScreen extends StatelessWidget {
  const CanvasEditorScreen({
    super.key,
    required this.baseImage,
    this.doneLabel = 'Next',
  });

  /// Base photo: a `File` (mobile/desktop) or `XFile` (web).
  final dynamic baseImage;
  final String doneLabel;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CanvasEditorCubit(),
      child: _CanvasEditorView(baseImage: baseImage, doneLabel: doneLabel),
    );
  }
}

class _CanvasEditorView extends StatefulWidget {
  const _CanvasEditorView({required this.baseImage, required this.doneLabel});

  final dynamic baseImage;
  final String doneLabel;

  @override
  State<_CanvasEditorView> createState() => _CanvasEditorViewState();
}

class _CanvasEditorViewState extends State<_CanvasEditorView> {
  final GlobalKey _boundaryKey = GlobalKey();
  final ImagePicker _picker = ImagePicker();
  bool _exporting = false;

  CanvasEditorCubit get _cubit => context.read<CanvasEditorCubit>();

  Future<void> _addText() async {
    final result = await Navigator.of(context).push<TextEntryResult>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => const TextEntryOverlay(),
      ),
    );
    if (result == null) return;
    _cubit.addText(result.text);
    // The freshly added element is the selected one; restyle it.
    final id = _cubit.state.selectedId;
    final element = _cubit.state.elements.where((e) => e.id == id).toList();
    if (element.isNotEmpty && element.first is TextElement) {
      _cubit.replaceElement(
        (element.first as TextElement).copyWith(
          color: result.color,
          fontFamily: result.fontFamily,
          clearFontFamily: result.fontFamily == null,
          hasBackground: result.hasBackground,
        ),
      );
    }
  }

  Future<void> _editText(TextElement element) async {
    final result = await Navigator.of(context).push<TextEntryResult>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => TextEntryOverlay(
          initialText: element.text,
          initialColor: element.color,
          initialFontFamily: element.fontFamily,
          initialHasBackground: element.hasBackground,
        ),
      ),
    );
    if (result == null) return;
    _cubit.replaceElement(
      element.copyWith(
        text: result.text,
        color: result.color,
        fontFamily: result.fontFamily,
        clearFontFamily: result.fontFamily == null,
        hasBackground: result.hasBackground,
      ),
    );
  }

  void _openStickerPicker() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => StickerPickerSheet(
        onEmoji: _cubit.addEmoji,
        onAsset: _cubit.addAssetSticker,
      ),
    );
  }

  Future<void> _insertPhoto() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 90,
    );
    if (picked == null) return;
    final bytes = await picked.readAsBytes();
    _cubit.addPhoto(bytes);
  }

  Future<void> _done() async {
    setState(() => _exporting = true);
    // Clear selection so the dashed border/handles aren't baked into the PNG.
    _cubit.select(null);
    await WidgetsBinding.instance.endOfFrame;
    final captured = await captureCanvas(_boundaryKey);
    if (!mounted) return;
    setState(() => _exporting = false);
    if (captured == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not export the canvas.')),
      );
      return;
    }
    Navigator.of(context).pop(captured);
  }

  Widget _baseImage() {
    final image = widget.baseImage;
    if (kIsWeb && image is XFile) {
      return Image.network(image.path, fit: BoxFit.cover);
    }
    if (image is XFile) {
      return Image.file(File(image.path), fit: BoxFit.cover);
    }
    if (image is File) {
      return Image.file(image, fit: BoxFit.cover);
    }
    return const ColoredBox(color: Colors.black);
  }

  Widget _contentFor(CanvasElement element) {
    if (element is TextElement) {
      return ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 280),
        child: Text(
          element.text,
          textAlign: element.textAlign,
          style: TextStyle(
            color: element.hasBackground ? Colors.black : element.color,
            fontFamily: element.fontFamily,
            fontWeight: element.fontWeight,
            fontSize: element.fontSize,
            backgroundColor: element.hasBackground ? element.color : null,
            shadows: element.hasBackground
                ? null
                : const [
                    Shadow(color: Colors.black45, blurRadius: 6),
                  ],
          ),
        ),
      );
    }
    if (element is StickerElement) {
      if (element.isEmoji) {
        return Text(element.emoji!, style: const TextStyle(fontSize: 72));
      }
      return Image.asset(element.assetPath!, width: 120, height: 120);
    }
    if (element is PhotoElement) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.memory(element.bytes, width: element.baseWidth),
      );
    }
    return const SizedBox.shrink();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          TextButton(
            onPressed: _exporting ? null : _done,
            child: _exporting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Text(
                    widget.doneLabel,
                    style: const TextStyle(
                      color: Color(0xFFD62976),
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: BlocBuilder<CanvasEditorCubit, CanvasEditorState>(
              builder: (context, state) {
                final sorted = [...state.elements]
                  ..sort((a, b) => a.zIndex.compareTo(b.zIndex));
                return RepaintBoundary(
                  key: _boundaryKey,
                  child: ClipRect(
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        _baseImage(),
                        // Tap empty space to deselect.
                        Positioned.fill(
                          child: GestureDetector(
                            behavior: HitTestBehavior.translucent,
                            onTap: () => _cubit.select(null),
                          ),
                        ),
                        // Committed pen strokes.
                        Positioned.fill(
                          child: IgnorePointer(
                            child: CustomPaint(
                              painter: PenPainter(strokes: state.strokes),
                            ),
                          ),
                        ),
                        // Draggable elements.
                        for (final element in sorted)
                          EditableElement(
                            key: ValueKey(element.id),
                            element: element,
                            selected: state.selectedId == element.id,
                            onChanged: _cubit.replaceElement,
                            onSelected: () => _cubit.bringToFront(element.id),
                            onDelete: () => _cubit.removeElement(element.id),
                            onEdit: element is TextElement
                                ? () => _editText(element)
                                : null,
                            child: _contentFor(element),
                          ),
                        // Pen capture layer sits on top while drawing.
                        if (state.isDrawing)
                          Positioned.fill(
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onPanStart: (d) =>
                                  _cubit.beginStroke(d.localPosition),
                              onPanUpdate: (d) =>
                                  _cubit.extendStroke(d.localPosition),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          _Toolbar(
            onAddText: _addText,
            onAddSticker: _openStickerPicker,
            onAddPhoto: _insertPhoto,
            onUndo: _cubit.undo,
          ),
          const _DrawControls(),
          SizedBox(height: MediaQuery.of(context).padding.bottom),
        ],
      ),
    );
  }
}

class _Toolbar extends StatelessWidget {
  const _Toolbar({
    required this.onAddText,
    required this.onAddSticker,
    required this.onAddPhoto,
    required this.onUndo,
  });

  final VoidCallback onAddText;
  final VoidCallback onAddSticker;
  final VoidCallback onAddPhoto;
  final VoidCallback onUndo;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CanvasEditorCubit, CanvasEditorState>(
      builder: (context, state) {
        final cubit = context.read<CanvasEditorCubit>();
        return Container(
          color: Colors.black,
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _ToolButton(
                icon: Icons.title,
                label: 'Text',
                onTap: onAddText,
              ),
              _ToolButton(
                icon: Icons.emoji_emotions_outlined,
                label: 'Sticker',
                onTap: onAddSticker,
              ),
              _ToolButton(
                icon: Icons.add_photo_alternate_outlined,
                label: 'Photo',
                onTap: onAddPhoto,
              ),
              _ToolButton(
                icon: Icons.brush_outlined,
                label: 'Draw',
                active: state.isDrawing,
                onTap: () => cubit.setTool(
                  state.isDrawing ? CanvasTool.move : CanvasTool.draw,
                ),
              ),
              _ToolButton(
                icon: Icons.undo,
                label: 'Undo',
                onTap: onUndo,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ToolButton extends StatelessWidget {
  const _ToolButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final color = active ? const Color(0xFFD62976) : Colors.white;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 26),
          const SizedBox(height: 2),
          Text(label, style: TextStyle(color: color, fontSize: 11)),
        ],
      ),
    );
  }
}

/// Pen color + width controls, only shown while the draw tool is active.
class _DrawControls extends StatelessWidget {
  const _DrawControls();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CanvasEditorCubit, CanvasEditorState>(
      builder: (context, state) {
        if (!state.isDrawing) return const SizedBox.shrink();
        final cubit = context.read<CanvasEditorCubit>();
        return Container(
          color: Colors.black,
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
          child: Column(
            children: [
              Row(
                children: [
                  const Icon(Icons.line_weight, color: Colors.white, size: 18),
                  Expanded(
                    child: Slider(
                      min: 2,
                      max: 30,
                      value: state.penWidth,
                      activeColor: const Color(0xFFD62976),
                      onChanged: cubit.setPenWidth,
                    ),
                  ),
                ],
              ),
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    for (final color in kCanvasColors)
                      GestureDetector(
                        onTap: () => cubit.setPenColor(color),
                        child: Container(
                          width: 28,
                          height: 28,
                          margin: const EdgeInsets.symmetric(horizontal: 5),
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: state.penColor == color
                                  ? const Color(0xFFD62976)
                                  : Colors.white,
                              width: state.penColor == color ? 3 : 1.5,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
