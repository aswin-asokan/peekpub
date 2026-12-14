import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/shared/ui/responsive_layout.dart';

/// Keeps the list and the detail navigator mounted across window resizes.
class ListDetailLayout extends StatelessWidget {
  const ListDetailLayout({
    super.key,
    required this.list,
    this.listMessenger,
    required this.detail,
    required this.selection,
    required this.onClear,
  });

  final Widget list;
  final GlobalKey<ScaffoldMessengerState>? listMessenger;
  final Widget detail;
  final String? selection;
  final VoidCallback onClear;

  static bool canSplit(BuildContext context, double width) {
    final extra = (MediaQuery.textScalerOf(context).scale(16) - 16).clamp(
      0,
      32,
    );
    return width >= ResponsiveLayout.splitBreakpoint &&
        width >=
            ResponsiveLayout.railWidth +
                ResponsiveLayout.minListWidth +
                ResponsiveLayout.minDetailWidth +
                1 +
                extra * 12;
  }

  @override
  Widget build(BuildContext context) {
    final split = PaneMode.isSplit(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = split
            ? (constraints.maxWidth * .42).clamp(
                ResponsiveLayout.minListWidth,
                ResponsiveLayout.maxListWidth,
              )
            : constraints.maxWidth;
        return Stack(
          fit: StackFit.expand,
          children: [
            PositionedDirectional(
              start: 0,
              width: width,
              top: 0,
              bottom: 0,
              child: Visibility(
                maintainState: true,
                visible: split || selection == null,
                child: ListSelection(
                  value: split ? selection : null,
                  onClear: onClear,
                  child: ScaffoldMessenger(key: listMessenger, child: list),
                ),
              ),
            ),
            PositionedDirectional(
              start: split ? width + 1 : 0,
              end: 0,
              top: 0,
              bottom: 0,
              child: Visibility(
                maintainState: true,
                visible: split || selection != null,
                // Keep the snackbar host alive when the navigator returns to
                // its empty detail page.
                child: ScaffoldMessenger(child: Scaffold(body: detail)),
              ),
            ),
            if (split)
              PositionedDirectional(
                start: width,
                width: 1,
                top: 0,
                bottom: 0,
                child: const VerticalDivider(width: 1),
              ),
          ],
        );
      },
    );
  }
}

class ListSelection extends InheritedWidget {
  const ListSelection({
    super.key,
    required this.value,
    required this.onClear,
    required super.child,
  });
  final String? value;
  final VoidCallback onClear;

  static ListSelection? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ListSelection>();

  static void clear(BuildContext context) {
    final selection = maybeOf(context);
    if (selection?.value != null) selection!.onClear();
  }

  @override
  bool updateShouldNotify(ListSelection oldWidget) => value != oldWidget.value;
}

class SelectableRow extends StatelessWidget {
  const SelectableRow({super.key, required this.value, required this.child});
  final String value;
  final Widget child;

  static bool isSelected(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<_SelectedRowScope>()
          ?.selected ??
      false;

  @override
  Widget build(BuildContext context) {
    final selected = ListSelection.maybeOf(context)?.value == value;
    return Semantics(
      selected: selected,
      child: _SelectedRowScope(selected: selected, child: child),
    );
  }
}

class _SelectedRowScope extends InheritedWidget {
  const _SelectedRowScope({required this.selected, required super.child});
  final bool selected;

  @override
  bool updateShouldNotify(_SelectedRowScope oldWidget) =>
      selected != oldWidget.selected;
}

class PaneMode extends InheritedWidget {
  const PaneMode({super.key, required this.split, required super.child});
  final bool split;
  static bool isSplit(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<PaneMode>()?.split ?? false;
  @override
  bool updateShouldNotify(PaneMode oldWidget) => split != oldWidget.split;
}
