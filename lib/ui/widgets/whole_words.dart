import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Text that never breaks inside a word: it wraps between words as any text
/// does, and where its longest word is wider than the room there is, the
/// whole text is drawn smaller, so that the word stays in one piece (#2459,
/// #2461). Without this a word too wide for its line is torn wherever the
/// line ends, a vowel sign away from its letter.
///
/// [child] is a text, or something as simple: its intrinsic widths are read.
/// Nothing changes where every word fits.
class WholeWords extends SingleChildRenderObjectWidget {
  const WholeWords({super.key, this.oneLine, required Widget super.child});

  /// How small the text may be drawn to keep all of it on one line, as a part
  /// of its size: 0 for always one line, null to wrap between words. Below it
  /// the text wraps. For a word in a script that writes no spaces, which may
  /// be broken after any letter, and for a label that has one line only.
  final double? oneLine;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderWholeWords(oneLine: oneLine);

  @override
  void updateRenderObject(BuildContext context, RenderWholeWords renderObject) {
    renderObject.oneLine = oneLine;
  }
}

class RenderWholeWords extends RenderProxyBox {
  RenderWholeWords({this._oneLine});

  double? _oneLine;
  set oneLine(double? value) {
    if (value == _oneLine) return;
    _oneLine = value;
    markNeedsLayout();
  }

  double _scale = 1;

  /// How large the text is drawn, as a part of its size.
  double get scale => _scale;

  double _scaleFor(double maxWidth) {
    final child = this.child;
    if (child == null || !maxWidth.isFinite || maxWidth <= 0) return 1;
    final oneLine = _oneLine;
    if (oneLine != null) {
      final line = child.getMaxIntrinsicWidth(double.infinity);
      if (line <= maxWidth) return 1;
      if (maxWidth / line >= oneLine) return maxWidth / line;
    }
    final word = child.getMinIntrinsicWidth(double.infinity);
    return word <= maxWidth ? 1 : maxWidth / word;
  }

  BoxConstraints _inner(BoxConstraints constraints, double scale) =>
      scale == 1 ? constraints : constraints / scale;

  @override
  double computeMinIntrinsicWidth(double height) => _oneLine == null
      ? super.computeMinIntrinsicWidth(height)
      : super.computeMaxIntrinsicWidth(height);

  @override
  double computeMinIntrinsicHeight(double width) {
    final scale = _scaleFor(width);
    return super.computeMinIntrinsicHeight(width / scale) * scale;
  }

  @override
  double computeMaxIntrinsicHeight(double width) {
    final scale = _scaleFor(width);
    return super.computeMaxIntrinsicHeight(width / scale) * scale;
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return constraints.smallest;
    final scale = _scaleFor(constraints.maxWidth);
    return constraints.constrain(
      child.getDryLayout(_inner(constraints, scale)) * scale,
    );
  }

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final scale = _scaleFor(constraints.maxWidth);
    final line = child?.getDryBaseline(_inner(constraints, scale), baseline);
    return line == null ? null : line * scale;
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    final line = child?.getDistanceToActualBaseline(baseline);
    return line == null ? null : line * _scale;
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    _scale = _scaleFor(constraints.maxWidth);
    child.layout(_inner(constraints, _scale), parentUsesSize: true);
    size = constraints.constrain(child.size * _scale);
  }

  Matrix4 get _transform => Matrix4.diagonal3Values(_scale, _scale, 1);

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_scale == 1) {
      layer = null;
      super.paint(context, offset);
      return;
    }
    layer = context.pushTransform(
      needsCompositing,
      offset,
      _transform,
      super.paint,
      oldLayer: layer is TransformLayer ? layer as TransformLayer? : null,
    );
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    if (_scale != 1) transform.multiply(_transform);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    if (_scale == 1) return super.hitTestChildren(result, position: position);
    return result.addWithPaintTransform(
      transform: _transform,
      position: position,
      hitTest: (result, position) =>
          super.hitTestChildren(result, position: position),
    );
  }
}

/// How much of its size a [word] of a script written without spaces (Chinese,
/// Japanese, Thai) may lose to stay on one line, for [WholeWords.oneLine]:
/// null for text that has spaces, whose lines break between its words, and
/// for text too long to be a word. [least] is the part of its size it keeps
/// at least; below it the text wraps after all.
double? wordOnOneLine(String word, {double least = 0.6}) {
  final text = word.trim();
  if (text.contains(RegExp(r'\s'))) return null;
  final length = text.characters.length;
  return length > _longestWord ? null : math.min(least, 1);
}

const int _longestWord = 12;
