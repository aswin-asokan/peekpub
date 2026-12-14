import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';

// Define platform enum
enum PlatformType { android, ios, web, windows, macos, linux }

class Platforms extends StatelessWidget {
  final PlatformType platform;

  const Platforms({super.key, required this.platform});

  @override
  Widget build(BuildContext context) {
    final Map<PlatformType, String> platformPaths = {
      PlatformType.android: "assets/icons/Android.svg",
      PlatformType.ios: "assets/icons/Apple.svg",
      PlatformType.web: "assets/icons/chrome.svg",
      PlatformType.windows: "assets/icons/Windows.svg",
      PlatformType.macos: "assets/icons/MacOS.svg",
      PlatformType.linux: "assets/icons/Ubuntu-logo.svg",
    };

    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(AppStyles.itemGap),
      decoration: BoxDecoration(
        color: colors.secondaryContainer,
        borderRadius: BorderRadius.circular(AppStyles.smallRadius),
      ),
      child: SvgPicture.asset(
        platformPaths[platform]!,
        height: AppStyles.platformIconSize,
        width: AppStyles.platformIconSize,
        colorFilter: ColorFilter.mode(
          colors.onSecondaryContainer,
          BlendMode.srcIn,
        ),
      ),
    );
  }
}
