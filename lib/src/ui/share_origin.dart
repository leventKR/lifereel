import 'package:flutter/widgets.dart';

/// Anchor rect for the iOS share sheet. iPad presents it as a popover and
/// share_plus fails without a non-empty origin; phones and Android ignore it.
Rect? shareOriginOf(BuildContext context) {
  final box = context.findRenderObject();
  if (box is! RenderBox || !box.hasSize || box.size.isEmpty) return null;
  return box.localToGlobal(Offset.zero) & box.size;
}
