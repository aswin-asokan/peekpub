import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';

enum UpdateStatus {
  upToDate(AppStyles.positiveSurface, AppStyles.positiveText),
  updateAvailable(Color(0xffffe3c7), Color(0xff873600));

  const UpdateStatus(this._lightBackground, this._lightForeground);

  final Color _lightBackground;
  final Color _lightForeground;

  ({Color background, Color foreground}) colorsFor(ColorScheme scheme) {
    if (scheme.brightness == Brightness.light) {
      return (background: _lightBackground, foreground: _lightForeground);
    }
    return (
      background: Color.alphaBlend(
        _lightForeground.withValues(alpha: .55),
        scheme.secondary,
      ),
      foreground: _lightBackground,
    );
  }
}
