/// The slots of the nav bar from its start edge, with the play slot in the middle.
enum NavSlot { matches, ranking, play, squad, network }

/// The play slot's width; the four tabs share the rest of the bar.
const navPlaySlotWidth = 76.0;

/// The bar's padding on each side, inside its border.
const navInnerPadding = 4.0;

/// Which slot is [distanceFromStart] from the bar's start edge, in a bar [barWidth] wide. The
/// start edge is the right one in Arabic, so the caller measures from there.
NavSlot findNavSlotAt({
  required double distanceFromStart,
  required double barWidth,
}) {
  final inner = distanceFromStart - navInnerPadding;
  final tabWidth = (barWidth - 2 * navInnerPadding - navPlaySlotWidth) / 4;
  if (inner < tabWidth) return NavSlot.matches;
  if (inner < 2 * tabWidth) return NavSlot.ranking;
  if (inner < 2 * tabWidth + navPlaySlotWidth) return NavSlot.play;
  if (inner < 3 * tabWidth + navPlaySlotWidth) return NavSlot.squad;
  return NavSlot.network;
}
