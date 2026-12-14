import 'package:material_ui/material_ui.dart';

abstract final class AppStyles {
  static const sheetPadding = EdgeInsets.fromLTRB(20, 4, 20, 20);
  static const fabClearance = 88.0;
  static const compactActionIconSize = 18.0;
  static const moderateSurface = Color(0xffffefc9);
  static const moderateText = Color(0xff62430d);
  static const lowSurface = Color(0xfff9dfe1);
  static const lowText = Color(0xff782b35);
  static const badgeInset = 4.0;
  static const tightGap = 5.0;
  static const smallGap = 8.0;
  static const itemGap = 10.0;
  static const languageGap = 12.0;
  static const inputInset = 14.0;
  static const rowGap = 15.0;
  static const feedbackInset = 16.0;
  static const sectionGap = 20.0;
  static const settingsGroupGap = 25.0;
  static const cardPadding = EdgeInsets.symmetric(vertical: 15, horizontal: 20);

  static const smallRadius = 8.0;
  static const buttonRadius = 10.0;
  static const cardRadius = 20.0;
  static const dividerThickness = 1.0;
  static const metadataDividerWidth = 15.0;
  static const buttonMinHeight = 50.0;
  static const searchToolbarHeight = 64.0;
  static const platformIconSize = 25.0;
  static const settingsIconSize = 25.0;
  static const actionIconSize = 20.0;
  static const feedbackIconSize = 48.0;
  static const settingsLogoHeight = 100.0;
  static const aboutLogoHeight = 90.0;
  static const versionBadgeWidth = 80.0;

  static const mutedFeedbackColor = Colors.grey;
  static const positiveSurface = Color(0xffdff3e4);
  static const positiveText = Color(0xff23553b);

  static BoxDecoration cardDecoration(Color color) => BoxDecoration(
    color: color,
    borderRadius: const BorderRadius.all(Radius.circular(cardRadius)),
    boxShadow: const [
      BoxShadow(color: Color(0x1e000000), offset: Offset(0, 2), blurRadius: 10),
    ],
  );

  static RoundedRectangleBorder buttonShape(double radius) =>
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius));
}
