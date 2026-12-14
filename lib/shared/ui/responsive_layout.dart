abstract final class ResponsiveLayout {
  static const wideBreakpoint = 600.0;
  static const splitBreakpoint = 960.0;
  static const railWidth = 80.0;
  static const minListWidth = 400.0;
  static const maxListWidth = 540.0;
  static const minDetailWidth = 475.0;
  static const wideGutter = 32.0;
  static const readingWidth = 840.0;
  static const brandingRowWidth = 300.0;
  static const metadataRowWidth = 220.0;

  static bool isWide(double width) => width >= wideBreakpoint;
}
