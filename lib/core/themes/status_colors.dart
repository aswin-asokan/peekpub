import 'package:material_ui/material_ui.dart';

typedef StatusPair = ({Color background, Color foreground});

class StatusColors extends ThemeExtension<StatusColors> {
  const StatusColors({
    required this.good,
    required this.moderate,
    required this.low,
    required this.update,
  });

  final StatusPair good;
  final StatusPair moderate;
  final StatusPair low;
  final StatusPair update;

  static StatusColors forBrightness(Brightness brightness) {
    StatusPair pair(int light, int dark) {
      final inverted = brightness == Brightness.dark;
      return (
        background: Color(inverted ? dark : light),
        foreground: Color(inverted ? light : dark),
      );
    }

    return StatusColors(
      good: pair(0xffdff3e4, 0xff23553b),
      moderate: pair(0xffffefc9, 0xff62430d),
      low: pair(0xfff9dfe1, 0xff782b35),
      update: pair(0xffffe3c7, 0xff873600),
    );
  }

  @override
  StatusColors copyWith({
    StatusPair? good,
    StatusPair? moderate,
    StatusPair? low,
    StatusPair? update,
  }) => StatusColors(
    good: good ?? this.good,
    moderate: moderate ?? this.moderate,
    low: low ?? this.low,
    update: update ?? this.update,
  );

  @override
  StatusColors lerp(StatusColors? other, double t) {
    // Switch both colors together to keep labels legible during theme changes.
    return other == null || t < .5 ? this : other;
  }
}
