import 'package:flutter/widgets.dart';

// What the app's own keyboards do to the answer field (`BrailleKeyboard`,
// `IpaKeyboard`).

/// Puts [text] in place of [controller]'s selection, or at the cursor; at the
/// end where the field has no cursor yet. [onChanged] is told the new text.
void typeInto(
  TextEditingController controller,
  String text,
  ValueChanged<String>? onChanged,
) {
  final value = controller.value;
  final selection = value.selection;
  final start = selection.isValid ? selection.start : value.text.length;
  final end = selection.isValid ? selection.end : value.text.length;
  final next = value.text.replaceRange(start, end, text);
  controller.value = TextEditingValue(
    text: next,
    selection: TextSelection.collapsed(offset: start + text.length),
  );
  onChanged?.call(next);
}

/// Deletes [controller]'s selection, or with none what is before the cursor,
/// back to where [startOf] says it starts (given the text and the cursor).
/// Nothing happens in an empty field or at its start. [onChanged] is told the
/// new text.
void deleteBack(
  TextEditingController controller,
  ValueChanged<String>? onChanged, {
  required int Function(String text, int cursor) startOf,
}) {
  final value = controller.value;
  final selection = value.selection;
  if (value.text.isEmpty) return;
  var start = selection.isValid ? selection.start : value.text.length;
  final end = selection.isValid ? selection.end : value.text.length;
  if (start == end) {
    if (start == 0) return;
    start = startOf(value.text, start);
  }
  final next = value.text.replaceRange(start, end, '');
  controller.value = TextEditingValue(
    text: next,
    selection: TextSelection.collapsed(offset: start),
  );
  onChanged?.call(next);
}
