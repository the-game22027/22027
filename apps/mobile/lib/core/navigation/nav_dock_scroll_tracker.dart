/// Decides when the floating nav bar shrinks: scrolling down a page leaves only its icons,
/// scrolling back up (or being near the top) brings the labels back. Plain Dart, so it is tested
/// without a widget; the app shell feeds it the scroll notifications of the tab on screen.
class NavDockScrollTracker {
  /// Closer to the top than this, the bar is always full.
  static const nearTopPixels = 24.0;

  /// How far a page must move one way before the bar follows, so a small jitter changes nothing.
  static const travelToChange = 14.0;

  double _travel = 0;
  bool _isCompact = false;

  bool get isCompact => _isCompact;

  /// [pixels] is where the page is, [delta] how far it moved since the last update (positive when
  /// the content moves up, the player reading further down). Returns whether the bar is compact.
  bool follow({required double pixels, required double delta}) {
    if (pixels < nearTopPixels) {
      _travel = 0;
      return _isCompact = false;
    }
    // A change of direction starts counting again.
    if (delta != 0 && (delta > 0) != (_travel > 0)) _travel = 0;
    _travel += delta;
    if (_travel > travelToChange) _isCompact = true;
    if (_travel < -travelToChange) _isCompact = false;
    return _isCompact;
  }

  /// A tab was switched: the new page starts with the full bar.
  void reset() {
    _travel = 0;
    _isCompact = false;
  }
}
