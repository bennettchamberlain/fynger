import 'package:flutter/material.dart';
import 'package:fynger/features/canvas_editor/models/canvas_element.dart';

/// Wraps a single [CanvasElement]'s visual [child] and makes it draggable,
/// pinch-scalable and rotatable with one gesture (Instagram-style).
///
/// Position is driven by [element.center], an offset measured from the centre
/// of the parent Stack. The element is centred via [Align] and then
/// transformed, so translate/rotate/scale all pivot around its own middle.
class EditableElement extends StatefulWidget {
  const EditableElement({
    super.key,
    required this.element,
    required this.selected,
    required this.child,
    required this.onChanged,
    required this.onSelected,
    required this.onDelete,
    this.onEdit,
  });

  final CanvasElement element;
  final bool selected;
  final Widget child;
  final ValueChanged<CanvasElement> onChanged;
  final VoidCallback onSelected;
  final VoidCallback onDelete;
  final VoidCallback? onEdit;

  @override
  State<EditableElement> createState() => _EditableElementState();
}

class _EditableElementState extends State<EditableElement> {
  late double _startScale;
  late double _startRotation;
  late Offset _startCenter;

  static const double _minScale = 0.2;
  static const double _maxScale = 8.0;

  void _onScaleStart(ScaleStartDetails details) {
    widget.onSelected();
    _startScale = widget.element.scale;
    _startRotation = widget.element.rotation;
    _startCenter = widget.element.center;
  }

  void _onScaleUpdate(ScaleUpdateDetails details) {
    final newScale = (_startScale * details.scale).clamp(_minScale, _maxScale);
    final newRotation = _startRotation + details.rotation;
    // focalPointDelta is the incremental drag of the gesture's focal point.
    _startCenter = _startCenter + details.focalPointDelta;
    widget.onChanged(
      widget.element.copyWith(
        center: _startCenter,
        scale: newScale,
        rotation: newRotation,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.element;
    final transform = Matrix4.identity()
      ..translateByDouble(e.center.dx, e.center.dy, 0, 1)
      ..rotateZ(e.rotation)
      ..scaleByDouble(e.scale, e.scale, 1, 1);

    return Align(
      alignment: Alignment.center,
      child: Transform(
        alignment: Alignment.center,
        transform: transform,
        child: GestureDetector(
          behavior: HitTestBehavior.deferToChild,
          onTap: widget.onSelected,
          onDoubleTap: widget.onEdit,
          onScaleStart: _onScaleStart,
          onScaleUpdate: _onScaleUpdate,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: widget.selected
                    ? BoxDecoration(
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.9),
                          width: 1.2,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      )
                    : null,
                child: widget.child,
              ),
              if (widget.selected) ...[
                Positioned(
                  top: -14,
                  left: -14,
                  child: _Handle(
                    icon: Icons.close,
                    background: Colors.black54,
                    onTap: widget.onDelete,
                  ),
                ),
                if (widget.onEdit != null)
                  Positioned(
                    top: -14,
                    right: -14,
                    child: _Handle(
                      icon: Icons.edit,
                      background: const Color(0xFFD62976),
                      onTap: widget.onEdit!,
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Handle extends StatelessWidget {
  const _Handle({
    required this.icon,
    required this.background,
    required this.onTap,
  });

  final IconData icon;
  final Color background;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: background,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 1.5),
        ),
        child: Icon(icon, size: 16, color: Colors.white),
      ),
    );
  }
}
