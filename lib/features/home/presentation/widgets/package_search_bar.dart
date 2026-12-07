import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/features/home/presentation/widgets/package_search_style.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/ui/app_layout.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';

class PackageSearchBar extends StatelessWidget {
  const PackageSearchBar.launcher({
    super.key,
    required VoidCallback this._onPressed,
  }) : _controller = null,
       _onChanged = null;

  const PackageSearchBar.field({
    super.key,
    required TextEditingController this._controller,
    required ValueChanged<String> this._onChanged,
  }) : _onPressed = null;

  final VoidCallback? _onPressed;
  final TextEditingController? _controller;
  final ValueChanged<String>? _onChanged;

  @override
  Widget build(BuildContext context) {
    final control = _buildControl(context);
    if (_controller == null) return _layout(control, 0);

    final animation = ModalRoute.of(context)?.animation;
    if (animation == null || MediaQuery.disableAnimationsOf(context)) {
      return _layout(control, 1);
    }
    return AnimatedBuilder(
      animation: animation,
      child: control,
      builder: (context, child) =>
          _layout(child!, Curves.easeOutCubic.transform(animation.value)),
    );
  }

  Widget _layout(Widget child, double progress) => AppLayout(
    compactGutter:
        AppStyles.rowGap - (AppStyles.rowGap - AppStyles.itemGap) * progress,
    childGutter: AppStyles.itemGap * progress,
    child: child,
  );

  Widget _buildControl(BuildContext context) {
    final controller = _controller;
    final foreground = PackageSearchStyle.foreground(context);
    final background = PackageSearchStyle.background(context);
    final textStyle = context.textTheme.titleSmall?.copyWith(color: foreground);
    final hint = context.loc.search;

    if (controller == null) {
      return TextButton(
        onPressed: _onPressed,
        style: TextButton.styleFrom(
          minimumSize: const Size(0, PackageSearchStyle.height),
          padding: EdgeInsets.zero,
          backgroundColor: background,
          foregroundColor: foreground,
          textStyle: textStyle,
          shape: const StadiumBorder(),
        ),
        child: Row(
          children: [
            const SizedBox(
              width: kMinInteractiveDimension,
              child: HugeIcon(icon: HugeIcons.strokeRoundedSearch01, size: 24),
            ),
            Expanded(
              child: Text(
                hint,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: kMinInteractiveDimension),
          ],
        ),
      );
    }

    const border = OutlineInputBorder(
      borderRadius: PackageSearchStyle.radius,
      borderSide: BorderSide.none,
    );
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) => Semantics(
        label: hint,
        child: TextField(
          controller: controller,
          autofocus: true,
          textInputAction: TextInputAction.search,
          textAlign: TextAlign.start,
          onChanged: _onChanged,
          style: textStyle,
          decoration: InputDecoration(
            filled: true,
            fillColor: background,
            constraints: const BoxConstraints.tightFor(
              height: PackageSearchStyle.height,
            ),
            contentPadding: const EdgeInsets.symmetric(
              vertical: AppStyles.smallGap,
              horizontal: AppStyles.inputInset,
            ),
            prefixIconConstraints: const BoxConstraints(
              minWidth: kMinInteractiveDimension,
              minHeight: PackageSearchStyle.height,
            ),
            prefixIcon: IconButton(
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              onPressed: () {
                Navigator.pop(context);
              },
              icon: HugeIcon(
                icon: HugeIcons.strokeRoundedArrowLeft01,
                color: foreground,
              ),
            ),
            suffixIcon: value.text.isEmpty
                ? null
                : IconButton(
                    tooltip: context.loc.clearSearch,
                    onPressed: () {
                      controller.clear();
                      _onChanged?.call('');
                    },
                    icon: HugeIcon(
                      icon: HugeIcons.strokeRoundedCancel01,
                      color: foreground,
                    ),
                  ),
            focusedBorder: border,
            enabledBorder: border,
            border: border,
          ),
        ),
      ),
    );
  }
}
