import 'dart:typed_data';

import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';

class ProjectIcon extends StatelessWidget {
  const ProjectIcon(this.bytes, {super.key, this.size = 40});

  final Uint8List? bytes;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final fallback = ColoredBox(
      color: colors.primaryContainer,
      child: Icon(
        Symbols.folder_rounded,
        fill: 1,
        size: size * .6,
        color: colors.onPrimaryContainer,
      ),
    );
    final image = bytes;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppStyles.languageGap),
      child: SizedBox.square(
        dimension: size,
        child: image == null
            ? fallback
            : Image.memory(
                image,
                fit: BoxFit.contain,
                excludeFromSemantics: true,
                errorBuilder: (_, _, _) => fallback,
              ),
      ),
    );
  }
}
