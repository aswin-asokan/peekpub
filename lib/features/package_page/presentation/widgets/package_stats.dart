import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/features/package_page/domain/package_score.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';
import 'package:trelza_peekpub/shared/widgets/custom_container.dart';

class PackageStats extends StatelessWidget {
  const PackageStats({super.key, required this.score});

  final Future<PackageScore?> score;

  @override
  Widget build(BuildContext context) {
    final loc = context.loc;
    final numbers = NumberFormat.decimalPattern(loc.localeName);
    return FutureBuilder<PackageScore?>(
      future: score,
      builder: (context, snapshot) {
        final stats = snapshot.data;
        final missing = snapshot.connectionState == ConnectionState.waiting
            ? '…'
            : '—';
        String count(int? value) =>
            value == null ? missing : numbers.format(value);
        final values = [
          (loc.packageDownloads, count(stats?.downloads), TextAlign.start),
          (loc.packageLikes, count(stats?.likes), TextAlign.center),
          (
            loc.packagePoints,
            stats?.points == null || stats?.maxPoints == null
                ? missing
                : '${stats!.points}/${stats.maxPoints}',
            TextAlign.end,
          ),
        ];
        return CustomContainer(
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                final narrow =
                    constraints.maxWidth <
                    MediaQuery.textScalerOf(context).scale(320);
                final metrics = <Widget>[];
                for (final (title, number, alignment) in values) {
                  final label = Text(
                    title,
                    textAlign: narrow ? TextAlign.start : alignment,
                    style: context.textTheme.bodySmall,
                  );
                  final value = Text(
                    number,
                    textAlign: narrow ? TextAlign.end : alignment,
                    style: context.textTheme.titleMedium?.copyWith(
                      color: context.colorScheme.primary,
                    ),
                  );
                  metrics.add(
                    narrow
                        ? Row(
                            spacing: AppStyles.smallGap,
                            children: [
                              Expanded(child: label),
                              Flexible(
                                child: Align(
                                  alignment: AlignmentDirectional.centerEnd,
                                  child: value,
                                ),
                              ),
                            ],
                          )
                        : Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [value, label],
                            ),
                          ),
                  );
                }
                return narrow
                    ? Column(spacing: AppStyles.smallGap, children: metrics)
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: AppStyles.smallGap,
                        children: metrics,
                      );
              },
            ),
          ],
        );
      },
    );
  }
}
