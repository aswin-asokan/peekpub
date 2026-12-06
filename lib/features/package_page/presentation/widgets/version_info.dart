import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';
import 'package:trelza_peekpub/shared/ui/responsive_layout.dart';

class VersionInfo extends StatelessWidget {
  const VersionInfo({super.key, required this.title, required this.info});
  final String title;
  final String info;
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: context.textTheme.bodyMedium),
        Text(info, style: context.textTheme.bodySmall),
      ],
    );
  }
}

class VersionDate extends StatelessWidget {
  const VersionDate({super.key, required this.date, required this.sdkVersion});
  final String date;
  final String sdkVersion;
  @override
  Widget build(BuildContext context) {
    final published = VersionInfo(title: context.loc.published, info: date);
    final sdk = VersionInfo(
      title: "SDK ${context.loc.version}",
      info: sdkVersion,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < ResponsiveLayout.metadataRowWidth) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppStyles.smallGap,
            children: [published, sdk],
          );
        }
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: published),
              VerticalDivider(
                color: context.colorScheme.surfaceTint,
                thickness: AppStyles.dividerThickness,
                width: AppStyles.metadataDividerWidth,
              ),
              SizedBox(width: AppStyles.smallGap),
              Expanded(child: sdk),
            ],
          ),
        );
      },
    );
  }
}
