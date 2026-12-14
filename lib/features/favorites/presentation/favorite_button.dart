import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/extensions/feedback_extension.dart';

class FavoriteButton extends StatefulWidget {
  const FavoriteButton({
    super.key,
    required this.name,
    required this.favoriteId,
    required this.onRemove,
    this.onAdd,
  });

  final String name;
  final int? favoriteId;
  final Future<bool> Function(int id) onRemove;
  final Future<bool> Function()? onAdd;

  @override
  State<FavoriteButton> createState() => _FavoriteButtonState();
}

class _FavoriteButtonState extends State<FavoriteButton> {
  bool _saving = false;

  Future<void> _toggle() async {
    setState(() => _saving = true);
    final id = widget.favoriteId;
    final success = await (id == null ? widget.onAdd!() : widget.onRemove(id));
    if (!mounted) return;
    setState(() => _saving = false);
    if (!success) {
      context.showMessage(context.loc.favoriteStorageFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final saved = widget.favoriteId != null;
    return IconButton(
      tooltip: saved
          ? context.loc.favoriteRemove(widget.name)
          : context.loc.favoriteAdd(widget.name),
      color: context.colorScheme.error,
      icon: Icon(Symbols.favorite_rounded, fill: saved ? 1 : 0),
      onPressed: _saving || (!saved && widget.onAdd == null) ? null : _toggle,
    );
  }
}
