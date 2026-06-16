import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

/// Base class for anything that can be dragged, scaled and rotated on the
/// story/post canvas. Position is stored as the element's center expressed in
/// the canvas' local coordinate space (logical pixels).
abstract class CanvasElement extends Equatable {
  const CanvasElement({
    required this.id,
    required this.center,
    this.scale = 1.0,
    this.rotation = 0.0,
    this.zIndex = 0,
  });

  final String id;
  final Offset center;
  final double scale;
  final double rotation;
  final int zIndex;

  CanvasElement copyWith({
    Offset? center,
    double? scale,
    double? rotation,
    int? zIndex,
  });
}

/// Editable text overlay.
class TextElement extends CanvasElement {
  const TextElement({
    required super.id,
    required super.center,
    required this.text,
    this.color = Colors.white,
    this.fontFamily,
    this.fontWeight = FontWeight.w700,
    this.fontSize = 28.0,
    this.hasBackground = false,
    this.textAlign = TextAlign.center,
    super.scale,
    super.rotation,
    super.zIndex,
  });

  final String text;
  final Color color;
  final String? fontFamily;
  final FontWeight fontWeight;
  final double fontSize;
  final bool hasBackground;
  final TextAlign textAlign;

  @override
  TextElement copyWith({
    Offset? center,
    double? scale,
    double? rotation,
    int? zIndex,
    String? text,
    Color? color,
    String? fontFamily,
    bool clearFontFamily = false,
    FontWeight? fontWeight,
    double? fontSize,
    bool? hasBackground,
    TextAlign? textAlign,
  }) {
    return TextElement(
      id: id,
      center: center ?? this.center,
      scale: scale ?? this.scale,
      rotation: rotation ?? this.rotation,
      zIndex: zIndex ?? this.zIndex,
      text: text ?? this.text,
      color: color ?? this.color,
      fontFamily: clearFontFamily ? null : fontFamily ?? this.fontFamily,
      fontWeight: fontWeight ?? this.fontWeight,
      fontSize: fontSize ?? this.fontSize,
      hasBackground: hasBackground ?? this.hasBackground,
      textAlign: textAlign ?? this.textAlign,
    );
  }

  @override
  List<Object?> get props => [
    id,
    center,
    scale,
    rotation,
    zIndex,
    text,
    color,
    fontFamily,
    fontWeight,
    fontSize,
    hasBackground,
    textAlign,
  ];
}

/// A sticker - either a system emoji glyph or a bundled PNG asset.
class StickerElement extends CanvasElement {
  const StickerElement({
    required super.id,
    required super.center,
    this.emoji,
    this.assetPath,
    super.scale,
    super.rotation,
    super.zIndex,
  }) : assert(
         emoji != null || assetPath != null,
         'A sticker needs either an emoji or an assetPath',
       );

  final String? emoji;
  final String? assetPath;

  bool get isEmoji => emoji != null;

  @override
  StickerElement copyWith({
    Offset? center,
    double? scale,
    double? rotation,
    int? zIndex,
    String? emoji,
    String? assetPath,
  }) {
    return StickerElement(
      id: id,
      center: center ?? this.center,
      scale: scale ?? this.scale,
      rotation: rotation ?? this.rotation,
      zIndex: zIndex ?? this.zIndex,
      emoji: emoji ?? this.emoji,
      assetPath: assetPath ?? this.assetPath,
    );
  }

  @override
  List<Object?> get props => [
    id,
    center,
    scale,
    rotation,
    zIndex,
    emoji,
    assetPath,
  ];
}

/// A photo inserted on top of the base image. Holds decoded bytes so it works
/// identically on web and mobile (no File path juggling on the canvas).
class PhotoElement extends CanvasElement {
  const PhotoElement({
    required super.id,
    required super.center,
    required this.bytes,
    this.baseWidth = 160.0,
    super.scale,
    super.rotation,
    super.zIndex,
  });

  final Uint8List bytes;
  final double baseWidth;

  @override
  PhotoElement copyWith({
    Offset? center,
    double? scale,
    double? rotation,
    int? zIndex,
    Uint8List? bytes,
    double? baseWidth,
  }) {
    return PhotoElement(
      id: id,
      center: center ?? this.center,
      scale: scale ?? this.scale,
      rotation: rotation ?? this.rotation,
      zIndex: zIndex ?? this.zIndex,
      bytes: bytes ?? this.bytes,
      baseWidth: baseWidth ?? this.baseWidth,
    );
  }

  @override
  List<Object?> get props => [
    id,
    center,
    scale,
    rotation,
    zIndex,
    bytes,
    baseWidth,
  ];
}

/// A single freehand pen stroke: an ordered list of points plus its style.
class DrawnStroke extends Equatable {
  const DrawnStroke({
    required this.points,
    required this.color,
    required this.width,
  });

  final List<Offset> points;
  final Color color;
  final double width;

  DrawnStroke copyWith({List<Offset>? points, Color? color, double? width}) {
    return DrawnStroke(
      points: points ?? this.points,
      color: color ?? this.color,
      width: width ?? this.width,
    );
  }

  @override
  List<Object?> get props => [points, color, width];
}
