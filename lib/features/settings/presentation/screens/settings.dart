import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/features/settings/presentation/widgets/settings_options.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/widgets/custom_container.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';
import 'package:trelza_peekpub/shared/ui/app_layout.dart';
import 'package:trelza_peekpub/shared/ui/responsive_layout.dart';

class Settings extends StatelessWidget {
  const Settings({super.key, required this.onLanguage, required this.onAbout});

  final VoidCallback onLanguage;
  final VoidCallback onAbout;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.loc.settings, style: context.textTheme.titleLarge),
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
                      spacing: AppStyles.sectionGap,
                      text: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Trelza PeekPub",
                            style: context.textTheme.bodyLarge,
                          ),
                          Text(
                            context.loc.info,
                            style: context.textTheme.bodySmall,
                            maxLines: 5,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.justify,
                          ),
                        ],
                      ),
                      logo: Image.asset(
                        'assets/logo/logo.png',
                        height: AppStyles.settingsLogoHeight,
                      ),
                    ),
                  ],
                ),
                CustomContainer(
                  spacing: AppStyles.settingsGroupGap,
                  children: [
                    SettingsOptions(
                      icon: Icons.language,
                      title: context.loc.language,
                      onTap: onLanguage,
                    ),
                    SettingsOptions(
                      icon: Icons.info_outline,
                      title: context.loc.about,
                      onTap: onAbout,
                    ),
                  ],
                ),
                CustomContainer(
                  spacing: AppStyles.settingsGroupGap,
                  children: [
                    SettingsOptions(
                      icon: Icons.share,
                      title: context.loc.share,
                      onTap: () {
                        SharePlus.instance.share(
                          ShareParams(
                            text:
                                '${context.loc.shareInfo}, https://github.com/aswin-asokan/peekpub/releases',
                          ),
                        );
                      },
                    ),
                    SettingsOptions(
                      icon: Icons.apps,
                      title: context.loc.more,
                      onTap: () {
                        _launch("https://trelza-apps.vercel.app/");
                      },
                    ),
                    SettingsOptions(
                      icon: Icons.coffee_rounded,
                      title: context.loc.coffee,
                      onTap: () {
                        _launch("https://buymeacoffee.com/aswin_asokan");
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

void _launch(String urlString) async {
  final url = Uri.parse(urlString);
  if (await canLaunchUrl(url)) {
    await launchUrl(url);
  } else {
    throw Exception('Could not launch $urlString');
  }
}
