import 'package:flutter/material.dart' as m;

import '../l10n.dart';

/// Drop-in replacement for Flutter's Text that translates known UI strings
/// to the current app language. Files opt in with:
///   import 'package:flutter/material.dart' hide Text;
///   import '<path>/widgets/tr_text.dart';
class Text extends m.StatelessWidget {
  const Text(
    this.data, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
  }) : span = null;

  const Text.rich(
    this.span, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
  }) : data = null;

  final String? data;
  final m.InlineSpan? span;
  final m.TextStyle? style;
  final m.TextAlign? textAlign;
  final int? maxLines;
  final m.TextOverflow? overflow;
  final bool? softWrap;

  @override
  m.Widget build(m.BuildContext context) {
    if (span != null) {
      return m.Text.rich(
        span!,
        style: style,
        textAlign: textAlign,
        maxLines: maxLines,
        overflow: overflow,
        softWrap: softWrap,
      );
    }
    return m.Text(
      tr(data!),
      style: style,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
      softWrap: softWrap,
    );
  }
}
