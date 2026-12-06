import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/widgets/custom_container.dart';
import 'package:flutter_svg/svg.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';
import 'package:trelza_peekpub/shared/ui/app_layout.dart';
import 'package:trelza_peekpub/shared/ui/responsive_layout.dart';

class About extends StatelessWidget {
  const About({super.key});
  void _launch(String urlString) async {
    final url = Uri.parse(urlString);
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      throw Exception('Could not launch $urlString');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.loc.about, style: context.textTheme.titleLarge),
        centerTitle: true,
        backgroundColor: context.colorScheme.surface,
      ),
      body: AppLayout(
        maxWidth: ResponsiveLayout.settingsWidth,
        compactGutter: AppStyles.pageInset,
        child: SingleChildScrollView(
          physics: BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppStyles.pageInset),
            child: Column(
              spacing: AppStyles.sectionGap,
              children: [
                CustomContainer(
                  children: [
                    AppBrandingLayout(
                      text: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: AppStyles.itemGap,
                        children: [
                          Text(
                            "Trelza PeekPub",
                            style: context.textTheme.bodyLarge,
                          ),
                          Text(
                            "${context.loc.version}: 1.0.0\n${context.loc.published}: 15 May, 2025",
                            style: context.textTheme.bodySmall,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.justify,
                          ),
                        ],
                      ),
                      logo: Image.asset(
                        'assets/logo/logo.png',
                        height: AppStyles.aboutLogoHeight,
                      ),
                    ),
                  ],
                ),
                CustomContainer(
                  spacing: AppStyles.itemGap,
                  children: [
                    Text(
                      context.loc.description,
                      style: context.textTheme.titleMedium,
                    ),
                    Text(
                      context.loc.fullInfo,
                      style: context.textTheme.bodySmall,
                      textAlign: TextAlign.justify,
                    ),
                  ],
                ),
                CustomContainer(
                  spacing: AppStyles.itemGap,
                  children: [
                    Text(
                      context.loc.newFeatures,
                      style: context.textTheme.titleMedium,
                    ),
                    Text(
                      "• ${context.loc.favPack}\n• ${context.loc.showNewVer}",
                      style: context.textTheme.bodySmall,
                      textAlign: TextAlign.justify,
                    ),
                  ],
                ),
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    minWidth: double.infinity,
                    minHeight: AppStyles.buttonMinHeight,
                  ),
                  child: ElevatedButton(
                    style: ButtonStyle(
                      backgroundColor: WidgetStatePropertyAll(
                        context.colorScheme.primary,
                      ),
                      shape: WidgetStatePropertyAll(
                        AppStyles.buttonShape(AppStyles.buttonRadius),
                      ),
                    ),
                    onPressed: () {
                      _launch("https://github.com/aswin-asokan/peekpub");
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: AppStyles.itemGap,
                      children: [
                        SvgPicture.asset(
                          "assets/icons/github.svg",
                          height: AppStyles.actionIconSize,
                          colorFilter: ColorFilter.mode(
                            context.colorScheme.onPrimary,
                            BlendMode.srcIn,
                          ),
                        ),
                        Flexible(
                          child: Text(
                            "Github Page",
                            style: context.textTheme.labelMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
