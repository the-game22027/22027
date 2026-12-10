import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/segmented_tabs.dart';

/// Sliding segmented switch sharing the unified [SegmentedTabs] visual grammar across screens.
/// Ignores repeated taps on the already-selected option.
class SlidingSegments<T> extends StatelessWidget {
  const SlidingSegments({
    required this.options,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  /// Each option's value and its label, in reading order.
  final List<(T, String)> options;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) => SegmentedTabs<T>(
    options: options,
    selected: selected,
    onSelected: (value) {
      if (value == selected) return;
      onSelected(value);
    },
  );
}
