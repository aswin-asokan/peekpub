import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';

class SearchFilterChips<T> extends StatelessWidget {
  const SearchFilterChips({
    super.key,
    required this.labels,
    required this.selected,
    required this.onSelected,
  });

  final Map<T, String> labels;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: AppStyles.smallGap,
      children: [
        for (final MapEntry(key: filter, value: label) in labels.entries)
          ChoiceChip(
            key: ValueKey(filter),
            label: Text(label),
            selected: selected == filter,
            onSelected: (active) {
              if (active) onSelected(filter);
            },
          ),
      ],
    );
  }
}
