import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// A row of a word list: the [word], and beside it its [meaning], with an
/// optional [status] at the end. Where either would have to break inside a
/// word, or shrink, to stand beside the other, the word takes a line of its
/// own and the meaning goes under it (#2460).
class WordAndMeaning extends MultiChildRenderObjectWidget {
  WordAndMeaning({
    super.key,
    required Widget word,
    required Widget meaning,
    Widget? status,
    this.share = 0.5,
    this.gap = 12,
    this.centred = false,
  }) : super(children: <Widget>[word, meaning, ?status]);

  /// The part of the width beside the status that the word has.
  final double share;
  final double gap;

  /// Whether the word and the meaning beside it are centred across each
  /// other, not level at the top.
  final bool centred;

  @override
  RenderWordAndMeaning createRenderObject(BuildContext context) =>
      RenderWordAndMeaning(
        share: share,
        gap: gap,
        centred: centred,
        textDirection: Directionality.of(context),
      );

  @override
  void updateRenderObject(
    BuildContext context,
    RenderWordAndMeaning renderObject,
  ) => renderObject
    ..share = share
    ..gap = gap
    ..centred = centred
    ..textDirection = Directionality.of(context);
}

class _Slot extends ContainerBoxParentData<RenderBox> {}

class RenderWordAndMeaning extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _Slot>,
        RenderBoxContainerDefaultsMixin<RenderBox, _Slot> {
  RenderWordAndMeaning({
    required this._share,
    required this._gap,
    required this._centred,
    required this._textDirection,
  });

  double _share;
  set share(double value) {
    if (value == _share) return;
    _share = value;
    markNeedsLayout();
  }

  double _gap;
  set gap(double value) {
    if (value == _gap) return;
    _gap = value;
    markNeedsLayout();
  }

  bool _centred;
  set centred(bool value) {
    if (value == _centred) return;
    _centred = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  RenderBox get _word => firstChild!;
  RenderBox get _meaning => childAfter(_word)!;
  RenderBox? get _status => childAfter(_meaning);

  /// Between the word's line and the meaning under it.
  static const double _lead = 2;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _Slot) child.parentData = _Slot();
  }

  /// Where everything goes at [width]: measured, and when [place] is given,
  /// laid out with it.
  Size _lay(
    double width,
    Size Function(RenderBox child, BoxConstraints constraints) measure, {
    void Function(RenderBox child, Offset at, Size size)? place,
    double least = 0,
  }) {
    final status = _status;
    final mark = status == null
        ? Size.zero
        : measure(status, BoxConstraints(maxWidth: width / 2));
    final room = math.max(
      0.0,
      width - (status == null ? 0 : mark.width + _gap),
    );
    final wordRoom = math.max(0.0, (room - _gap) * _share);
    final meaningRoom = math.max(0.0, room - _gap - wordRoom);
    final beside =
        _word.getMinIntrinsicWidth(double.infinity) <= wordRoom &&
        _meaning.getMinIntrinsicWidth(double.infinity) <= meaningRoom;
    final word = measure(
      _word,
      BoxConstraints(maxWidth: beside ? wordRoom : room),
    );
    final meaning = measure(
      _meaning,
      BoxConstraints(maxWidth: beside ? meaningRoom : room),
    );
    final text = beside
        ? math.max(word.height, meaning.height)
        : word.height + _lead + meaning.height;
    // [least]: the height the row is given at least, which the text and the
    // status are centred in.
    final height = math.max(least, math.max(text, mark.height));
    if (place != null) {
      final top = _centred ? (height - text) / 2 : 0.0;
      double down(double own) => beside && _centred ? (text - own) / 2 : 0;
      place(_word, Offset(0, top + down(word.height)), word);
      place(
        _meaning,
        beside
            ? Offset(wordRoom + _gap, top + down(meaning.height))
            : Offset(0, top + word.height + _lead),
        meaning,
      );
      if (status != null) {
        place(
          status,
          Offset(width - mark.width, (height - mark.height) / 2),
          mark,
        );
      }
    }
    return Size(width, height);
  }

  double _widthOf(BoxConstraints constraints) => constraints.maxWidth.isFinite
      ? constraints.maxWidth
      : computeMaxIntrinsicWidth(double.infinity);

  @override
  void performLayout() {
    final width = _widthOf(constraints);
    size = constraints.constrain(
      _lay(
        width,
        (child, constraints) {
          child.layout(constraints, parentUsesSize: true);
          return child.size;
        },
        least: constraints.minHeight,
        place: (child, at, own) {
          (child.parentData! as _Slot).offset =
              _textDirection == TextDirection.rtl
              ? Offset(width - at.dx - own.width, at.dy)
              : at;
        },
      ),
    );
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.constrain(
    _lay(
      _widthOf(constraints),
      (child, constraints) => child.getDryLayout(constraints),
    ),
  );

  double _across(double Function(RenderBox child) of) {
    final status = _status;
    return of(_word) +
        _gap +
        of(_meaning) +
        (status == null ? 0 : _gap + of(status));
  }

  @override
  double computeMinIntrinsicWidth(double height) => math.max(
    _word.getMinIntrinsicWidth(double.infinity),
    _meaning.getMinIntrinsicWidth(double.infinity),
  );

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _across((child) => child.getMaxIntrinsicWidth(double.infinity));

  @override
  double computeMinIntrinsicHeight(double width) =>
      computeMaxIntrinsicHeight(width);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      getDryLayout(BoxConstraints(maxWidth: width)).height;

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
