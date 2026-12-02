import 'package:flutter/material.dart';

enum PaperMotionKind { none, open, share, download, close }

/// Geometry and timing of the transparent Blender-rendered resume clips.
class PaperMotion {
  PaperMotion._();

  static const _frames = <PaperMotionKind, int>{
    PaperMotionKind.open: 34,
    PaperMotionKind.share: 28,
    PaperMotionKind.download: 28,
    PaperMotionKind.close: 48,
  };
  static const frameMs = 42;
  static const videoAspect = 16 / 9;

  // The flat page within the 1280x720 renders, as frame fractions.
  static const pageLeft = 0.3445;
  static const pageTop = 0.1694;
  static const pageWidth = 0.3109;
  static const pageHeight = 0.7472;

  static Duration length(PaperMotionKind kind) =>
      Duration(milliseconds: (_frames[kind] ?? 0) * frameMs);

  static AssetImage image(PaperMotionKind kind) =>
      AssetImage('assets/paper/${kind.name}.webp');
}
