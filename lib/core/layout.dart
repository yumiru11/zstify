import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Height of the floating navigation pill.
const double kNavBarHeight = 68;

/// Minimum gap between the pill and the system gesture area.
const double kNavBarBottomGap = 10;

/// Height of the fade strip painted above the opaque bottom band.
const double kNavScrimFade = 16;

/// Height of the primary action button pinned above the navigation bar.
const double kPinnedActionHeight = 56;

double navBottomInset(BuildContext context) =>
    math.max(kNavBarBottomGap, MediaQuery.viewPaddingOf(context).bottom);

/// Distance from the bottom edge of the screen to the top of the nav pill.
double navTopOffset(BuildContext context) => kNavBarHeight + navBottomInset(context);

/// Bottom padding that keeps a pinned action button above the nav pill and
/// the shell's fade strip.
double pinnedActionBottom(BuildContext context) =>
    navTopOffset(context) + kNavScrimFade + 8;

/// Bottom padding for scroll views so the last item can clear the pinned
/// action button (or just the navigation bar when there is no action).
double scrollBottomPadding(BuildContext context, {required bool hasPinnedAction}) {
  final inset = navBottomInset(context);
  if (!hasPinnedAction) return 126 + inset;
  return pinnedActionBottom(context) + kPinnedActionHeight + 16;
}
