import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/ui/app_layout.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';
import 'package:trelza_peekpub/shared/ui/search_toolbar_style.dart';

class ToolbarSearchField extends StatelessWidget {
  const ToolbarSearchField.launcher({
    super.key,
    required VoidCallback this._onPressed,
  }) : _controller = null,
       _onChanged = null,
       _localHint = null;

  const ToolbarSearchField.route({
    super.key,
    required TextEditingController this._controller,
    required ValueChanged<String> this._onChanged,
  }) : _onPressed = null,
       _localHint = null;

  const ToolbarSearchField.local({
    super.key,
    required TextEditingController this._controller,
    required ValueChanged<String> this._onChanged,
    required String hint,
  }) : _onPressed = null,
       _localHint = hint;

  final VoidCallback? _onPressed;
  final TextEditingController? _controller;
  final ValueChanged<String>? _onChanged;
  final String? _localHint;

  @override
  Widget build(BuildContext context) {
    final control = _buildControl(context);
    if (_controller == null || _localHint != null) return _layout(control, 0);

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
    final foreground = SearchToolbarStyle.foreground(context);
    final background = SearchToolbarStyle.background(context);
    final textStyle = context.textTheme.titleSmall?.copyWith(color: foreground);
    final local = _localHint != null;
    final hint = _localHint ?? context.loc.search;

    if (controller == null) {
      return TextButton(
        onPressed: _onPressed,
        style: TextButton.styleFrom(
          minimumSize: const Size(0, SearchToolbarStyle.height),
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
      borderRadius: SearchToolbarStyle.radius,
      borderSide: BorderSide.none,
    );
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) => Semantics(
        label: hint,
        child: TextField(
          controller: controller,
          autofocus: !local,
          textInputAction: TextInputAction.search,
          textAlign: local ? TextAlign.center : TextAlign.start,
          onChanged: _onChanged,
          style: textStyle,
          decoration: InputDecoration(
            filled: true,
            fillColor: background,
            hintText: _localHint,
            hintStyle: textStyle,
            hintMaxLines: 1,
            constraints: const BoxConstraints.tightFor(
              height: SearchToolbarStyle.height,
            ),
            contentPadding: const EdgeInsets.symmetric(
              vertical: AppStyles.smallGap,
              horizontal: AppStyles.inputInset,
            ),
            prefixIconConstraints: const BoxConstraints(
              minWidth: kMinInteractiveDimension,
              minHeight: SearchToolbarStyle.height,
            ),
            prefixIcon: local
                ? Center(
                    widthFactor: 1,
                    child: HugeIcon(
                      icon: HugeIcons.strokeRoundedSearch01,
                      color: foreground,
                    ),
                  )
                : IconButton(
                    tooltip: MaterialLocalizations.of(context)
                        .backButtonTooltip,
                    onPressed: () => Navigator.pop(context),
                    icon: HugeIcon(
                      icon: HugeIcons.strokeRoundedArrowLeft01,
                      color: foreground,
                    ),
                  ),
            suffixIcon: value.text.isEmpty
                ? (local
                      ? const SizedBox(width: kMinInteractiveDimension)
                      : null)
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
