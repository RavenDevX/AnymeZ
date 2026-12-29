import 'package:anymex/l10n/l10n_extension.dart';
import 'package:anymex/controllers/settings/settings.dart';
import 'package:anymex/screens/other_features.dart';
import 'package:anymex/screens/settings/sub_settings/contributors/contributors.dart';
import 'package:anymex/screens/settings/sub_settings/widgets/about_deps.dart';
import 'package:anymex/utils/function.dart';
import 'package:anymex/utils/theme_extensions.dart';
import 'package:anymex/widgets/common/anymex_scaffold.dart';
import 'package:anymex/widgets/common/policy_sheet.dart';
import 'package:anymex/widgets/anymex_widgets/anymex_animated_logo.dart';
import 'package:anymex/widgets/non_widgets/snackbar.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:iconsax/iconsax.dart';
import 'package:package_info_plus/package_info_plus.dart' show PackageInfo;
import 'package:super_sliver_list/super_sliver_list.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:anymex/widgets/anymex_widgets/anymex_text.dart';

Future<void> launchUrlHelper(String link) async {
  final url = Uri.parse(link);
  try {
    final launched = await launchUrl(url, mode: LaunchMode.externalApplication);
    if (!launched) {
      snackBar(Get.context?.l10n.couldNotOpenLink ?? 'Could not open link');
    }
  } catch (_) {
    snackBar(Get.context?.l10n.couldNotOpenLink ?? 'Could not open link');
  }
}

class _ForkInfo {
  final String name;
  final String description;
  final String repoUrl;
  final String devName;
  final String devAvatarUrl;
  final String devProfileUrl;
  final String? discordUrl;

  const _ForkInfo({
    required this.name,
    required this.description,
    required this.repoUrl,
    required this.devName,
    required this.devAvatarUrl,
    required this.devProfileUrl,
    this.discordUrl,
  });
}

List<_ForkInfo> _forks = [
  _ForkInfo(
    name: 'NyanTV',
    description: Get.context!.l10n.anymexForkOptimisedForTv,
    repoUrl: 'https://github.com/NyanTV/NyanTV',
    devName: 'hoemotion',
    devAvatarUrl: 'https://avatars.githubusercontent.com/u/86238378?v=4',
    devProfileUrl: 'https://github.com/hoemotion',
    discordUrl: 'https://discord.gg/WWCdh2NpUv',
  ),
];

class _AddedFeatureItem {
  final IconData icon;
  final String title;
  final String subtitle;

  const _AddedFeatureItem({
    required this.icon,
    required this.title,
    required this.subtitle,
  });
}

const List<_AddedFeatureItem> _windowsForkFeatures = [
  _AddedFeatureItem(
    icon: Icons.movie_creation_outlined,
    title: 'In-player clip recorder',
    subtitle: 'Set IN and OUT with [ and ], fast FFmpeg copy, burned-sub Share Mode, and yt-dlp fallback.',
  ),
  _AddedFeatureItem(
    icon: Icons.download_for_offline_outlined,
    title: 'AnymeZ Downloader (MKV)',
    subtitle: 'Direct MKV/MP4 downloads, multi-audio preservation, separate/soft/hard subs, season range slider, and Downloads tab.',
  ),
  _AddedFeatureItem(
    icon: Icons.video_library_outlined,
    title: 'Local media hub & Fix Match',
    subtitle: 'Automatic cover and metadata matching, search, sorting, and manual cover/series linking for local folders.',
  ),
  _AddedFeatureItem(
    icon: Icons.auto_fix_high_outlined,
    title: 'Expanded D3D11 shaders',
    subtitle: 'Anime4K Ultra, bilateral denoise pre-pass, ArtCNN, CuNNy, FSRCNNX, RAVU, KrigBilateral, and SSimDownscaler.',
  ),
  _AddedFeatureItem(
    icon: Icons.cloud_off_outlined,
    title: 'Offline-first sync queue',
    subtitle: 'Queues AniList and MAL progress updates offline with automatic retry and conflict checks.',
  ),
  _AddedFeatureItem(
    icon: Icons.skip_next_outlined,
    title: '30s next-episode preloader',
    subtitle: 'Resolves and warms the next episode 30 seconds before playback ends for instant transitions.',
  ),
  _AddedFeatureItem(
    icon: Icons.swap_horiz_rounded,
    title: 'Provider switcher, jump dock & servers',
    subtitle: 'Switch provider mid-episode keeping position, Go to Top/EP/Bottom dock, Episode Range defaulting to All, global default/backup servers, and quick server pill.',
  ),
  _AddedFeatureItem(
    icon: Icons.subtitles_outlined,
    title: 'Subtitle & navigation upgrades',
    subtitle: 'Header-aware fetching, UTF-8/WebVTT fixes, English-first ranking, audio-based auto policy, Back/Forward history, and mouse side buttons.',
  ),
  _AddedFeatureItem(
    icon: Icons.extension_outlined,
    title: 'Desktop runtime & MAL browsing fixes',
    subtitle: 'Auto-initializes the extension bridge, hydrates saved Aniyomi repos, and falls back to Tenrai for guest MAL browsing without MAL_CLIENT_ID.',
  ),
  _AddedFeatureItem(
    icon: Icons.brightness_6_outlined,
    title: 'Theme fixes & brightness slider',
    subtitle: 'Light, OLED, and Liquid Mode fixes, faithful custom/monochrome colors, 50% to 150% brightness slider, and pinned Settings button.',
  ),
  _AddedFeatureItem(
    icon: Icons.install_desktop_rounded,
    title: 'Windows installer & dual uninstallers',
    subtitle: 'Inno Setup installer with standard uninstall (keeps data) and Full Clean uninstall, plus dedicated Documents\\AnymeZ storage.',
  ),
];

const String _upstreamRepoUrl = 'https://github.com/RyanYuuki/AnymeX';
const String _forkRepoUrl = 'https://github.com/RavenDevX/AnymeZ';
const String _forkMaintainerUrl = 'https://github.com/RavenDevX';
const String _forkTelegramBugReportUrl = 'https://t.me/AnymeZ/1';
const String _upstreamBaseVersion = 'v3.2.4';

class AboutPage extends StatefulWidget {
  const AboutPage({super.key});

  @override
  State<AboutPage> createState() => _AboutPageState();
}

class _AboutPageState extends State<AboutPage> {

  Widget _buildAvatar(String imageUrl, ColorScheme colors) {
    return ClipOval(
      child: CachedNetworkImage(
        imageUrl: imageUrl,
        width: 40,
        height: 40,
        fit: BoxFit.cover,
        placeholder: (_, __) => Container(
          width: 40,
          height: 40,
          color: colors.primaryContainer.opaque(0.5),
          child: Icon(Icons.person_rounded, color: colors.onPrimaryContainer, size: 20),
        ),
        errorWidget: (_, __, ___) => Container(
          width: 40,
          height: 40,
          color: colors.primaryContainer.opaque(0.5),
          child: Icon(Icons.person_rounded, color: colors.onPrimaryContainer, size: 20),
        ),
      ),
    );
  }

  Widget _wrapDesktopWidth(Widget child) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 860),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AnymeXScaffold(
      showHeader: true,
      headerTitle: context.l10n.about,
      body: Builder(
        builder: (ctx) => SuperListView(
                  padding: const EdgeInsets.fromLTRB(16.0, 0, 16.0, 32.0),
                  children: [
                    SizedBox(height: AnymeXHeaderScope.of(ctx)),
                    _wrapDesktopWidth(
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Column(
                            children: [
                              const SizedBox(height: 44),
                              Container(
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.surfaceContainer
                                      .opaque(0.5),
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black
                                          .opaque(0.1, iReallyMeanIt: true),
                                      blurRadius: 10,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  children: [
                                    const SizedBox(height: 54),
                                    FutureBuilder<PackageInfo>(
                                      future: PackageInfo.fromPlatform(),
                                      builder: (context, snapshot) {
                                        final version = snapshot.hasData
                                            ? snapshot.data!.version
                                            : '';
                                        return ProfileInfo(
                                          username: "AnymeZ",
                                          version: "v$version",
                                          subtitle:
                                              "Windows fork of AnymeX (based on $_upstreamBaseVersion)",
                                        );
                                      },
                                    ),
                                    const SizedBox(height: 12),
                                    InfoCard(
                                      onTap: () async {
                                        await launchUrlHelper(_upstreamRepoUrl);
                                      },
                                      leading: _buildAvatar(
                                        'https://avatars.githubusercontent.com/u/108048963?s=400&u=7f67531c27c5ebbbcde943f9576a0bfdb98909c8&v=4',
                                        theme.colorScheme,
                                      ),
                                      title: 'Original Author & Team (All Credit)',
                                      subtitle:
                                          'RyanYuuki & the AnymeX team created the core app, UI, and tracking engine.',
                                      trailing: IconButton(
                                        onPressed: () async {
                                          await launchUrlHelper(_upstreamRepoUrl);
                                        },
                                        icon: const Icon(Iconsax.code5),
                                        color: theme.colorScheme.primary,
                                      ),
                                    ),
                                    InfoCard(
                                      onTap: () async {
                                        await launchUrlHelper(_forkMaintainerUrl);
                                      },
                                      leading: _buildAvatar(
                                        'https://avatars.githubusercontent.com/u/280568437?v=4',
                                        theme.colorScheme,
                                      ),
                                      title: 'Windows Fork Maintainer',
                                      subtitle:
                                          'RAVEN (RavenDevX) · Windows features, fixes, and builds.',
                                      trailing: IconButton(
                                        onPressed: () async {
                                          await launchUrlHelper(_forkRepoUrl);
                                        },
                                        icon: const Icon(
                                            HugeIcons.strokeRoundedGithub),
                                        color: theme.colorScheme.primary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          Positioned(
                            top: 0,
                            left: 0,
                            right: 0,
                            child: Center(
                              child: Container(
                                  width: 88,
                                  height: 88,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: theme.colorScheme.surfaceContainerHigh,
                                    border: Border.all(
                                      color: theme.colorScheme.primary,
                                      width: 2.5,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black
                                            .opaque(0.2, iReallyMeanIt: true),
                                        blurRadius: 10,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: const AnymeXAnimatedLogo(
                                    size: 68,
                                    autoPlay: true,
                                  )),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _wrapDesktopWidth(
                      Container(
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainer.opaque(0.5),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: CustomSection(
                          icon: Icons.desktop_windows_rounded,
                          title: 'Added in AnymeZ (Windows)',
                          subtitle:
                              'Windows features added on top of upstream AnymeX $_upstreamBaseVersion',
                          items: _windowsForkFeatures
                              .map(
                                (feature) => CustomListTile(
                                  leading: Icon(feature.icon),
                                  title: feature.title,
                                  subtitle: feature.subtitle,
                                ),
                              )
                              .toList(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _wrapDesktopWidth(
                      Container(
                        decoration: BoxDecoration(
                            color: context.colors.surfaceContainer.opaque(0.5),
                            borderRadius: BorderRadius.circular(12)),
                        child: CustomSection(
                          icon: Iconsax.link_circle,
                          title: context.l10n.social,
                          subtitle:
                              'Upstream AnymeX community channels',
                          items: [
                            CustomListTile(
                              onTap: () async {
                                await launchUrlHelper(
                                    Get.find<Settings>().telegramUrl.value);
                              },
                              leading:
                                  const Icon(HugeIcons.strokeRoundedTelegram),
                              title: context.l10n.telegram,
                            ),
                            CustomListTile(
                              onTap: () async {
                                await launchUrlHelper(
                                    Get.find<Settings>().discordUrl.value);
                              },
                              leading: const Icon(HugeIcons.strokeRoundedDiscord),
                              title: context.l10n.discord,
                            ),
                            CustomListTile(
                              onTap: () async {
                                await launchUrlHelper(
                                    'https://www.reddit.com/r/AnymeX_/');
                              },
                              leading: const Icon(HugeIcons.strokeRoundedReddit),
                              title: context.l10n.reddit,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _wrapDesktopWidth(
                      Container(
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainer.opaque(0.5),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: CustomSection(
                          icon: Iconsax.code_circle,
                          title: context.l10n.development,
                          subtitle: context.l10n.exploreTheProjectAndContribute,
                          items: [
                            CustomListTile(
                              onTap: () async {
                                await launchUrlHelper(_forkRepoUrl);
                              },
                              leading: const Icon(HugeIcons.strokeRoundedGithub),
                              title: 'AnymeZ GitHub',
                              subtitle:
                                  'Windows fork source code and releases (RavenDevX/AnymeZ)',
                            ),
                            CustomListTile(
                              onTap: () async {
                                await launchUrlHelper('$_forkRepoUrl/issues');
                              },
                              leading: const Icon(Icons.bug_report),
                              title: 'AnymeZ Issues',
                              subtitle:
                                  'Report bugs or request Windows fork features',
                            ),
                            CustomListTile(
                              onTap: () async {
                                await launchUrlHelper(_forkTelegramBugReportUrl);
                              },
                              leading: const Icon(Icons.send_rounded),
                              title: 'AnymeZ Bug Reports (Telegram)',
                              subtitle:
                                  'Report bugs and follow updates on Telegram (t.me/AnymeZ/1)',
                            ),
                            CustomListTile(
                              onTap: () async {
                                await launchUrlHelper(_upstreamRepoUrl);
                              },
                              leading: const Icon(Iconsax.code5),
                              title: 'Upstream AnymeX (RyanYuuki)',
                              subtitle:
                                  'Original repository and multi-platform project',
                            ),
                            CustomListTile(
                              onTap: () {
                                navigate(() => const ContributorsPage());
                              },
                              leading: const Icon(Icons.group_rounded),
                              title: 'Upstream Contributors',
                              subtitle:
                                  'RyanYuuki and the AnymeX team who built the core app',
                            ),
                            CustomListTile(
                              onTap: () {
                                navigate(() => const _ForksPage());
                              },
                              leading: const Icon(Icons.call_split_rounded),
                              title: context.l10n.forks,
                              subtitle: context.l10n.communityForksOfAnymex,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _wrapDesktopWidth(
                      Container(
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainer.opaque(0.5),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: CustomSection(
                          icon: Iconsax.info_circle,
                          title: context.l10n.others,
                          subtitle: context.l10n.otherStuffs,
                          items: [
                            CustomListTile(
                              onTap: () async {
                                await showPolicySheet(context, PolicyType.tos);
                              },
                              leading: const Icon(HugeIcons.strokeRoundedPolicy),
                              title: context.l10n.termsOfServicePrivacyPolicy,
                            ),
                            CustomListTile(
                              onTap: () async {
                                await showPolicySheet(
                                    context, PolicyType.commentPolicy);
                              },
                              leading:
                                  const Icon(HugeIcons.strokeRoundedAlertSquare),
                              title: context.l10n.commentPolicy,
                            ),
                            CustomListTile(
                              onTap: () async {
                                snackBar(context.l10n.checkingForUpdates);
                                Get.find<Settings>().checkForUpdates(context, manualCheck: true);
                              },
                              leading: const Icon(Icons.system_update),
                              title: context.l10n.checkForUpdates,
                              subtitle:
                                  'Checks AnymeZ releases on RavenDevX/AnymeZ',
                            ),
                            CustomListTile(
                              leading: const Icon(Iconsax.toggle_on),
                              title: context.l10n.enableBetaUpdates,
                              subtitle: 'Checks AnymeZ pre-releases on GitHub',
                              trailing: Obx(
                                () => Switch(
                                  value: Get.find<Settings>()
                                      .enableBetaUpdates
                                      .value,
                                  onChanged: (value) {
                                    Get.find<Settings>()
                                        .saveBetaUpdateToggle(value);
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                )
      ),
    );
  }
}

class _ForksPage extends StatelessWidget {
  const _ForksPage();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    return AnymeXScaffold(
      body: Column(
        children: [
          NestedHeader(title: context.l10n.forks),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _forks.length,
              itemBuilder: (context, index) {
                final fork = _forks[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainer.opaque(0.5),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: colors.outlineVariant.withOpacity(0.35),
                      width: 1,
                    ),
                  ),
                  child: ListTile(
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    onTap: () async => launchUrlHelper(fork.repoUrl),
                    leading: CircleAvatar(
                      backgroundImage:
                          CachedNetworkImageProvider(fork.devAvatarUrl),
                      backgroundColor: colors.primaryContainer,
                    ),
                    title: AnymeXText(
                      fork.name,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AnymeXText(
                          fork.description,
                          style: TextStyle(
                            fontSize: 12,
                            color: colors.onSurface.withOpacity(0.6),
                          ),
                        ),
                        AnymeXText(
                          'by ${fork.devName}',
                          style: TextStyle(
                            fontSize: 11,
                            color: colors.primary,
                          ),
                        ),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(HugeIcons.strokeRoundedGithub),
                          onPressed: () async => launchUrlHelper(fork.repoUrl),
                        ),
                        if (fork.discordUrl != null)
                          IconButton(
                            icon: const Icon(HugeIcons.strokeRoundedDiscord),
                            onPressed: () async =>
                                launchUrlHelper(fork.discordUrl!),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
