import 'dart:convert';
import 'dart:io';

import 'package:anymex/controllers/source/source_controller.dart';
import 'package:anymex/controllers/watchium/watchium_service.dart';
import 'package:anymex/screens/anime/watch/controller/server_preference_helper.dart';
import 'package:anymex/screens/anime/watch/controls/widgets/ytdlp_downloads_panel.dart';
import 'package:anymex/services/local_library/local_library_paths.dart';
import 'package:anymex/services/media_tools/external_tools_service.dart';
import 'package:anymex/widgets/common/source_selector.dart';
import 'package:anymex/database/data_keys/keys.dart';
import 'package:anymex/screens/anime/widgets/comments/widgets/media_comments_panel.dart';
import 'package:anymex/screens/anime/watch/controller/player_controller.dart';
import 'package:anymex/screens/anime/watch/controls/widgets/control_button.dart';
import 'package:anymex/services/cast/widgets/cast_device_dialog.dart';
import 'package:anymex/widgets/anymex_widgets/anymex_popup_menu.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:anymex/l10n/l10n_extension.dart';

class PlayerControlItemMeta {
  final String id;
  final String name;
  final IconData icon;
  final String defaultSlot;

  const PlayerControlItemMeta({
    required this.id,
    required this.name,
    required this.icon,
    required this.defaultSlot,
  });
}

List<PlayerControlItemMeta> get playerControlCatalog => [
  const PlayerControlItemMeta(
    id: 'lock',
    name: 'Lock Controls',
    icon: Icons.lock_rounded,
    defaultSlot: 'top',
  ),
  const PlayerControlItemMeta(
    id: 'pip',
    name: 'Picture in Picture',
    icon: Icons.picture_in_picture_rounded,
    defaultSlot: 'top',
  ),
  const PlayerControlItemMeta(
    id: 'settings',
    name: 'Player Settings',
    icon: Icons.settings_rounded,
    defaultSlot: 'top',
  ),
  const PlayerControlItemMeta(
    id: 'chapters',
    name: 'Chapters',
    icon: Icons.bookmarks_rounded,
    defaultSlot: 'left',
  ),
  const PlayerControlItemMeta(
    id: 'playlist',
    name: 'Playlist',
    icon: Icons.playlist_play_rounded,
    defaultSlot: 'left',
  ),
  PlayerControlItemMeta(
    id: 'screenshot',
    name: Get.context!.l10n.screenshot,
    icon: Icons.photo_camera_rounded,
    defaultSlot: 'left',
  ),
  const PlayerControlItemMeta(
    id: 'comments',
    name: 'Comments',
    icon: Icons.forum_rounded,
    defaultSlot: 'left',
  ),
  const PlayerControlItemMeta(
    id: 'torrent',
    name: 'Torrent Files',
    icon: Icons.folder_zip_rounded,
    defaultSlot: 'left',
  ),
  PlayerControlItemMeta(
    id: 'shaders',
    name: Get.context!.l10n.shadersLabel,
    icon: Icons.tune_rounded,
    defaultSlot: 'right',
  ),
  const PlayerControlItemMeta(
    id: 'source',
    name: 'Quality',
    icon: Icons.high_quality_rounded,
    defaultSlot: 'right',
  ),
  const PlayerControlItemMeta(
    id: 'tracks',
    name: 'Subtitles',
    icon: Icons.subtitles_rounded,
    defaultSlot: 'right',
  ),
  const PlayerControlItemMeta(
    id: 'audio',
    name: 'Audio',
    icon: Icons.volume_up_rounded,
    defaultSlot: 'right',
  ),
  const PlayerControlItemMeta(
    id: 'sync_subs',
    name: 'Sync Subs',
    icon: Icons.sync_rounded,
    defaultSlot: 'popup',
  ),
  const PlayerControlItemMeta(
    id: 'speed',
    name: 'Speed',
    icon: Icons.speed_rounded,
    defaultSlot: 'right',
  ),
  PlayerControlItemMeta(
    id: 'orientation',
    name: Get.context!.l10n.orientationLabel,
    icon: Icons.screen_rotation_rounded,
    defaultSlot: 'popup',
  ),
  const PlayerControlItemMeta(
    id: 'aspect_ratio',
    name: 'Aspect Ratio',
    icon: Icons.fit_screen,
    defaultSlot: 'right',
  ),
  const PlayerControlItemMeta(
    id: 'external_player',
    name: 'External Player',
    icon: Icons.launch_rounded,
    defaultSlot: 'popup',
  ),
  const PlayerControlItemMeta(
    id: 'watch_together',
    name: 'Watch Together',
    icon: Icons.people_outline_rounded,
    defaultSlot: 'popup',
  ),
  const PlayerControlItemMeta(
    id: 'cast',
    name: 'Cast to Device',
    icon: Icons.cast_rounded,
    defaultSlot: 'popup',
  ),
  PlayerControlItemMeta(
    id: 'autoplay_next',
    name: Get.context!.l10n.autoPlayNextEpisode,
    icon: Icons.play_circle_outline_rounded,
    defaultSlot: 'top',
  ),
  const PlayerControlItemMeta(
    id: 'clip_tools',
    name: 'Clip Tools (IN / OUT / Cut)',
    icon: Icons.content_cut_rounded,
    defaultSlot: 'hidden',
  ),
  const PlayerControlItemMeta(
    id: 'ytdlp_download',
    name: 'AnymeZ Downloader',
    icon: Icons.download_rounded,
    defaultSlot: 'hidden',
  ),
  const PlayerControlItemMeta(
    id: 'provider_switch',
    name: 'Switch Provider',
    icon: Icons.swap_horiz_rounded,
    defaultSlot: 'hidden',
  ),
  const PlayerControlItemMeta(
    id: 'server_toggle',
    name: 'Quick Server Toggle',
    icon: Icons.dns_rounded,
    defaultSlot: 'hidden',
  ),
];

final RxInt playerControlsConfigRevision = 0.obs;

const List<String> anymezExtraControlIds = [
  'clip_tools',
  'ytdlp_download',
  'provider_switch',
  'server_toggle',
];

const List<String> _legacyClipControlIds = ['clip_in', 'clip_out', 'clip_save'];

Map<String, dynamic> _normalizedPlayerControlLists(Map<String, dynamic> config) {
  final top = List<String>.from(config['topButtonIds'] ?? const []);
  final left = List<String>.from(config['leftButtonIds'] ?? const []);
  final right = List<String>.from(config['rightButtonIds'] ?? const []);
  final popup = List<String>.from(config['popupButtonIds'] ?? const []);
  final hidden = List<String>.from(config['hiddenButtonIds'] ?? const []);
  final buttonConfigs =
      Map<String, dynamic>.from(config['buttonConfigs'] ?? const {});

  if (top.isEmpty &&
      left.isEmpty &&
      right.isEmpty &&
      popup.isEmpty &&
      hidden.isEmpty) {
    for (final item in playerControlCatalog) {
      if (item.defaultSlot == 'top') {
        top.add(item.id);
        buttonConfigs[item.id] = {'visible': true};
      } else if (item.defaultSlot == 'left') {
        left.add(item.id);
        buttonConfigs[item.id] = {'visible': true};
      } else if (item.defaultSlot == 'popup') {
        popup.add(item.id);
        buttonConfigs[item.id] = {'visible': true};
      } else if (item.defaultSlot == 'hidden') {
        hidden.add(item.id);
        buttonConfigs[item.id] = {'visible': false};
      } else {
        right.add(item.id);
        buttonConfigs[item.id] = {'visible': true};
      }
    }
  }

  // Migrate legacy split clip buttons into unified clip_tools
  String? migratedClipSlot;
  void stripLegacy(List<String> list, String slot) {
    for (final old in _legacyClipControlIds) {
      if (list.remove(old)) {
        migratedClipSlot ??= slot;
      }
    }
  }

  stripLegacy(top, 'top');
  stripLegacy(left, 'left');
  stripLegacy(right, 'right');
  stripLegacy(popup, 'popup');
  stripLegacy(hidden, 'hidden');
  for (final old in _legacyClipControlIds) {
    buttonConfigs.remove(old);
  }
  final hasClipTools = top.contains('clip_tools') ||
      left.contains('clip_tools') ||
      right.contains('clip_tools') ||
      popup.contains('clip_tools') ||
      hidden.contains('clip_tools');
  if (migratedClipSlot != null && !hasClipTools) {
    switch (migratedClipSlot) {
      case 'top':
        top.add('clip_tools');
        buttonConfigs['clip_tools'] = {'visible': true};
        break;
      case 'left':
        left.add('clip_tools');
        buttonConfigs['clip_tools'] = {'visible': true};
        break;
      case 'right':
        right.add('clip_tools');
        buttonConfigs['clip_tools'] = {'visible': true};
        break;
      case 'popup':
        popup.add('clip_tools');
        buttonConfigs['clip_tools'] = {'visible': true};
        break;
      default:
        hidden.add('clip_tools');
        buttonConfigs['clip_tools'] = {'visible': false};
        break;
    }
  }

  return {
    'topButtonIds': top,
    'leftButtonIds': left,
    'rightButtonIds': right,
    'popupButtonIds': popup,
    'hiddenButtonIds': hidden,
    'buttonConfigs': buttonConfigs,
  };
}

String getPlayerControlSlot(String id) {
  final lists = _normalizedPlayerControlLists(readPlayerControlConfig());
  if ((lists['topButtonIds'] as List<String>).contains(id)) return 'top';
  if ((lists['leftButtonIds'] as List<String>).contains(id)) return 'left';
  if ((lists['rightButtonIds'] as List<String>).contains(id)) return 'right';
  if ((lists['popupButtonIds'] as List<String>).contains(id)) return 'popup';
  return 'hidden';
}

void setPlayerControlSlot(String id, String slot) {
  final lists = _normalizedPlayerControlLists(readPlayerControlConfig());
  final top = lists['topButtonIds'] as List<String>;
  final left = lists['leftButtonIds'] as List<String>;
  final right = lists['rightButtonIds'] as List<String>;
  final popup = lists['popupButtonIds'] as List<String>;
  final hidden = lists['hiddenButtonIds'] as List<String>;
  final buttonConfigs = lists['buttonConfigs'] as Map<String, dynamic>;

  top.remove(id);
  left.remove(id);
  right.remove(id);
  popup.remove(id);
  hidden.remove(id);

  switch (slot) {
    case 'top':
      top.add(id);
      buttonConfigs[id] = {'visible': true};
      break;
    case 'left':
      left.add(id);
      buttonConfigs[id] = {'visible': true};
      break;
    case 'right':
      right.add(id);
      buttonConfigs[id] = {'visible': true};
      break;
    case 'popup':
      popup.add(id);
      buttonConfigs[id] = {'visible': true};
      break;
    default:
      hidden.add(id);
      buttonConfigs[id] = {'visible': false};
      break;
  }

  PlayerUiKeys.bottomControlsSettings.set(json.encode({
    'topButtonIds': top,
    'leftButtonIds': left,
    'rightButtonIds': right,
    'popupButtonIds': popup,
    'hiddenButtonIds': hidden,
    'buttonConfigs': buttonConfigs,
  }));
  playerControlsConfigRevision.value++;
}

bool isAnymeZPlayerControlShown(String id) => getPlayerControlSlot(id) != 'hidden';

void setAnymeZPlayerControlShown(String id, bool shown) {
  setPlayerControlSlot(id, shown ? 'left' : 'hidden');
}

class PlayerClipToolsPill extends StatelessWidget {
  final PlayerController controller;
  final double height;
  final double borderRadius;
  final Color? backgroundColor;

  const PlayerClipToolsPill({
    super.key,
    required this.controller,
    this.height = 48,
    this.borderRadius = 16,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final bg = backgroundColor ?? colors.surfaceContainerHighest;

    return Obx(() {
      final inSec = controller.clipStartSec.value;
      final outSec = controller.clipEndSec.value;
      final inLabel =
          inSec != null ? ExternalToolsService.formatTimestamp(inSec) : 'IN';
      final outLabel =
          outSec != null ? ExternalToolsService.formatTimestamp(outSec) : 'OUT';
      final hasRange = inSec != null && outSec != null;

      Widget segment({
        required IconData icon,
        required String label,
        required String tooltip,
        required VoidCallback onTap,
        bool active = false,
      }) {
        final fg = active ? colors.primary : colors.onSurface;
        return Tooltip(
          message: tooltip,
          child: InkWell(
            onTap: onTap,
            child: Container(
              height: height,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              alignment: Alignment.center,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 17, color: fg),
                  const SizedBox(width: 4),
                  Text(
                    label,
                    style: TextStyle(
                      fontFamily: 'Linotte',
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: fg,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }

      return Material(
        color: bg,
        borderRadius: BorderRadius.circular(borderRadius),
        clipBehavior: Clip.antiAlias,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            segment(
              icon: Icons.first_page_rounded,
              label: inLabel,
              tooltip: 'Mark clip IN ([)',
              onTap: controller.markClipIn,
              active: inSec != null,
            ),
            Container(
              width: 1,
              height: height * 0.45,
              color: colors.outline.withValues(alpha: 0.25),
            ),
            segment(
              icon: Icons.last_page_rounded,
              label: outLabel,
              tooltip: 'Mark clip OUT (])',
              onTap: controller.markClipOut,
              active: outSec != null,
            ),
            Container(
              width: 1,
              height: height * 0.45,
              color: colors.outline.withValues(alpha: 0.25),
            ),
            segment(
              icon: Icons.content_cut_rounded,
              label: 'Clip',
              tooltip: 'Save Clip (FFmpeg)',
              onTap: () => controller.openClipDialog(context),
              active: hasRange,
            ),
          ],
        ),
      );
    });
  }
}

bool isAnymeZControlManagedInConfig(
  Map<String, dynamic> config,
  Iterable<String> ids,
) {
  final all = <String>{
    ...List<String>.from(config['topButtonIds'] ?? const []),
    ...List<String>.from(config['leftButtonIds'] ?? const []),
    ...List<String>.from(config['rightButtonIds'] ?? const []),
    ...List<String>.from(config['popupButtonIds'] ?? const []),
    ...List<String>.from(config['hiddenButtonIds'] ?? const []),
  };
  return ids.any(all.contains);
}

String playerClipInShortLabel(PlayerController controller) {
  final sec = controller.clipStartSec.value;
  return sec != null ? 'IN ${ExternalToolsService.formatTimestamp(sec)}' : '[ IN';
}

String playerClipOutShortLabel(PlayerController controller) {
  final sec = controller.clipEndSec.value;
  return sec != null ? 'OUT ${ExternalToolsService.formatTimestamp(sec)}' : '] OUT';
}

String playerProviderShortLabel(PlayerController controller) {
  if (!Get.isRegistered<SourceController>()) return 'Provider';
  final sc = Get.find<SourceController>();
  if (controller.isSwitchingProvider.value) return 'Switching...';
  final active = sc.activeSource.value ??
      (sc.installedExtensions.isNotEmpty ? sc.installedExtensions.first : null);
  final name = (active?.name ?? 'Provider').trim();
  return name.isEmpty ? 'Provider' : name;
}

String playerServerShortLabel(PlayerController controller) {
  final tracks = controller.episodeTracks;
  if (tracks.isEmpty) return 'Server';
  final current = controller.selectedVideo.value ?? tracks.first;
  return ServerPreferenceHelper.shortLabel(current, allTracks: tracks);
}

void openPlayerProviderSheet(
  BuildContext context,
  PlayerController controller,
) {
  if (!Get.isRegistered<SourceController>()) return;
  final sc = Get.find<SourceController>();
  final installed = sc.installedExtensions.toList();
  if (installed.isEmpty || controller.isSwitchingProvider.value) return;
  final active = sc.activeSource.value ?? installed.first;
  controller.isProviderSheetOpened.value = true;
  controller.showControls.value = true;
  SourceSelectorWidget.openSheet(
    context,
    activeSource: active,
    installedSources: installed,
    isManga: false,
    onSourceSelected: (source) {
      controller.switchProvider(source);
    },
    onSubSourceSelected: (sub) {
      controller.switchProvider(sub);
    },
  ).whenComplete(() {
    controller.isProviderSheetOpened.value = false;
  });
}

void handlePlayerServerQuickToggle(PlayerController controller) {
  controller.showControls.value = true;
  final tracks = controller.episodeTracks.toList();
  if (tracks.isEmpty) {
    controller.isSourcePaneOpened.value = true;
    return;
  }
  final current = controller.selectedVideo.value ?? tracks.first;
  final toggle = ServerPreferenceHelper.resolveQuickToggleTarget(
    tracks: tracks,
    current: current,
    defaultLabel: controller.defaultServerQuality.value,
    backupLabel: controller.backupServerQuality.value,
  );
  if (toggle.target != null) {
    controller.setServerTrack(toggle.target!);
  } else {
    controller.isSourcePaneOpened.value = true;
  }
}

List<Widget> buildEnabledAnymeZPlayerButtons(
  BuildContext context,
  PlayerController controller,
) {
  final config = readPlayerControlConfig();
  final enabledIds = <String>[
    ...List<String>.from(config['topButtonIds'] ?? const []),
    ...List<String>.from(config['leftButtonIds'] ?? const []),
    ...List<String>.from(config['rightButtonIds'] ?? const []),
    ...List<String>.from(config['popupButtonIds'] ?? const []),
  ];
  final hiddenIds =
      List<String>.from(config['hiddenButtonIds'] ?? const []).toSet();
  final buttonConfigs =
      Map<String, dynamic>.from(config['buttonConfigs'] ?? const {});
  final buttonMap = buildPlayerControlButtonMap(context, controller);
  final seen = <String>{};
  final widgets = <Widget>[];
  for (final id in enabledIds) {
    if (!anymezExtraControlIds.contains(id) || !seen.add(id)) continue;
    if (hiddenIds.contains(id)) continue;
    final entry = buttonConfigs[id] as Map<String, dynamic>?;
    if (entry != null && entry['visible'] == false) continue;
    if (!shouldDisplayPlayerControl(id, controller)) continue;
    final btn = buttonMap[id];
    if (btn != null) widgets.add(btn);
  }
  return widgets;
}

Map<String, dynamic> readPlayerControlConfig() {
  final raw = PlayerUiKeys.bottomControlsSettings.get<String>('{}');
  try {
    return Map<String, dynamic>.from(json.decode(raw) as Map);
  } catch (_) {
    return {};
  }
}

List<String> resolvePlayerTopButtonIds(Map<String, dynamic> decodedConfig) {
  if (decodedConfig.containsKey('topButtonIds')) {
    return List<String>.from(decodedConfig['topButtonIds'] ?? []);
  }
  return ['lock', 'pip', 'settings'];
}

List<String> resolvePlayerPopupButtonIds(Map<String, dynamic> decodedConfig) {
  if (decodedConfig.containsKey('popupButtonIds')) {
    return List<String>.from(decodedConfig['popupButtonIds'] ?? []);
  }
  return [];
}

String playerControlLabel(
  BuildContext context,
  PlayerController controller,
  String id,
) {
  if (id == 'orientation') {
    return controller.isOrientationLocked.value
        ? context.l10n.unlockOrientation
        : context.l10n.lockOrientation;
  }
  if (id == 'clip_in') {
    return playerClipInShortLabel(controller);
  }
  if (id == 'clip_out') {
    return playerClipOutShortLabel(controller);
  }
  if (id == 'provider_switch') {
    return playerProviderShortLabel(controller);
  }
  if (id == 'server_toggle') {
    return 'Server (${playerServerShortLabel(controller)})';
  }
  for (final item in playerControlCatalog) {
    if (item.id == id) return item.name;
  }
  return switch (id) {
    'airplay' => 'AirPlay',
    _ => id,
  };
}

IconData playerControlIcon(PlayerController controller, String id) {
  if (id == 'orientation') {
    return controller.isOrientationLocked.value
        ? Icons.screen_lock_rotation_rounded
        : Icons.screen_rotation_rounded;
  }
  if (id == 'watch_together' &&
      Get.isRegistered<WatchiumService>() &&
      Get.find<WatchiumService>().inRoom.value) {
    return Icons.people_rounded;
  }
  if (id == 'autoplay_next') {
    return controller.settings.autoPlayNextEpisode
        ? Icons.play_circle_filled_rounded
        : Icons.play_circle_outline_rounded;
  }
  for (final item in playerControlCatalog) {
    if (item.id == id) return item.icon;
  }
  return switch (id) {
    'airplay' => Icons.airplay_rounded,
    _ => Icons.more_horiz_rounded,
  };
}

Widget buildPlayerPopupMenuButton(
  BuildContext context,
  PlayerController controller,
  List<String> popupIds, {
  Widget? child,
}) {
  return AnymeXPopupMenuButton<String>(
    items: [
      for (final id in popupIds)
        AnymeXMenuItem<String>(
          value: id,
          title: playerControlLabel(context, controller, id),
          leadingIcon: playerControlIcon(controller, id),
        ),
    ],
    onSelected: (id) {
      if (id != null) {
        triggerPlayerControlAction(context, controller, id);
      }
    },
    child: child ??
        const Padding(
          padding: EdgeInsets.all(6),
          child: Icon(
            Icons.more_horiz_rounded,
            size: 22,
          ),
        ),
  );
}

void triggerPlayerControlAction(
  BuildContext context,
  PlayerController controller,
  String id,
) {
  switch (id) {
    case 'playlist':
      controller.isEpisodePaneOpened.value =
          !controller.isEpisodePaneOpened.value;
      break;
    case 'screenshot':
      controller.captureCurrentFrame(context);
      break;
    case 'autoplay_next':
      controller.settings.autoPlayNextEpisode =
          !controller.settings.autoPlayNextEpisode;
      break;
    case 'comments':
      controller.isCommentsPaneOpened.value =
          !controller.isCommentsPaneOpened.value;
      break;
    case 'chapters':
      controller.isChaptersPaneOpened.value =
          !controller.isChaptersPaneOpened.value;
      break;
    case 'shaders':
      controller.openColorProfileBottomSheet(context);
      break;
    case 'source':
      controller.isSourcePaneOpened.value =
          !controller.isSourcePaneOpened.value;
      break;
    case 'tracks':
      controller.isTracksPaneOpened.value =
          !controller.isTracksPaneOpened.value;
      break;
    case 'audio':
      controller.isAudioPaneOpened.value =
          !controller.isAudioPaneOpened.value;
      break;
    case 'sync_subs':
      controller.isSyncSubsPaneOpened.value =
          !controller.isSyncSubsPaneOpened.value;
      break;
    case 'speed':
      controller.isSpeedPaneOpened.value =
          !controller.isSpeedPaneOpened.value;
      break;
    case 'orientation':
      controller.toggleOrientation();
      break;
    case 'aspect_ratio':
      controller.toggleVideoFit();
      break;
    case 'external_player':
      controller.launchExternalPlayer();
      break;
    case 'cast':
      CastDeviceDialog.show(context, controller);
      break;
    case 'clip_tools':
      controller.openClipDialog(context);
      break;
    case 'clip_in':
      controller.markClipIn();
      break;
    case 'clip_out':
      controller.markClipOut();
      break;
    case 'clip_save':
      controller.openClipDialog(context);
      break;
    case 'ytdlp_download':
      controller.downloadCurrentEpisodeWithYtDlp(context: context);
      break;
    case 'provider_switch':
      openPlayerProviderSheet(context, controller);
      break;
    case 'server_toggle':
      handlePlayerServerQuickToggle(controller);
      break;
    case 'lock':
      controller.isLocked.value = true;
      break;
    case 'pip':
      controller.enterPip();
      break;
    case 'airplay':
      controller.showAirPlayPicker();
      break;
    case 'settings':
      if (controller.isPreview) return;
      controller.isSettingsPaneOpened.value =
          !controller.isSettingsPaneOpened.value;
      break;
    case 'watch_together':
      if (!Get.isRegistered<WatchiumService>()) return;
      final watchium = Get.find<WatchiumService>();
      if (watchium.inRoom.value) {
        watchium.isPartyPaneOpened.value = !watchium.isPartyPaneOpened.value;
      } else {
        controller.isWatchTogetherPaneOpened.value =
            !controller.isWatchTogetherPaneOpened.value;
      }
      break;
    default:
      break;
  }
}

Map<String, Widget> buildPlayerControlButtonMap(
  BuildContext context,
  PlayerController controller,
) {
  return {
    'chapters': ControlButton(
      icon: Icons.bookmarks_rounded,
      onPressed: () {
        controller.isChaptersPaneOpened.value =
            !controller.isChaptersPaneOpened.value;
      },
      tooltip: context.l10n.chapters,
      compact: true,
    ),
    'playlist': ControlButton(
      icon: Icons.playlist_play_rounded,
      onPressed: () {
        controller.isEpisodePaneOpened.value =
            !controller.isEpisodePaneOpened.value;
      },
      tooltip: context.l10n.playlist,
      compact: true,
    ),
    'screenshot': ControlButton(
      icon: Icons.photo_camera_rounded,
      onPressed: () => controller.captureCurrentFrame(context),
      tooltip: context.l10n.screenshot,
      compact: true,
    ),
    'shaders': ControlButton(
      icon: Icons.tune_rounded,
      onPressed: () => controller.openColorProfileBottomSheet(context),
      tooltip: context.l10n.shadersColorProfiles,
      compact: true,
    ),
    'source': ControlButton(
      icon: Icons.high_quality_rounded,
      onPressed: () {
        controller.isSourcePaneOpened.value =
            !controller.isSourcePaneOpened.value;
      },
      tooltip: context.l10n.playerQuality,
      compact: true,
    ),
    'tracks': ControlButton(
      icon: Icons.subtitles_rounded,
      onPressed: () {
        controller.isTracksPaneOpened.value =
            !controller.isTracksPaneOpened.value;
      },
      tooltip: context.l10n.playerSubtitles,
      compact: true,
    ),
    'audio': ControlButton(
      icon: Icons.volume_up_rounded,
      onPressed: () {
        controller.isAudioPaneOpened.value =
            !controller.isAudioPaneOpened.value;
      },
      tooltip: context.l10n.audio,
      compact: true,
    ),
    'sync_subs': ControlButton(
      icon: Icons.sync_rounded,
      onPressed: () {
        controller.isSyncSubsPaneOpened.value =
            !controller.isSyncSubsPaneOpened.value;
      },
      tooltip: context.l10n.syncSubtitles,
      compact: true,
    ),
    'speed': ControlButton(
      icon: Icons.speed_rounded,
      onPressed: () {
        controller.isSpeedPaneOpened.value =
            !controller.isSpeedPaneOpened.value;
      },
      tooltip: context.l10n.playerSpeed,
      compact: true,
    ),
    'orientation': Obx(() {
      final isLocked = controller.isOrientationLocked.value;
      return ControlButton(
        icon: isLocked
            ? Icons.screen_lock_rotation_rounded
            : Icons.screen_rotation_rounded,
        onPressed: () => controller.toggleOrientation(),
        tooltip: isLocked ? context.l10n.unlockOrientation : context.l10n.lockOrientation,
        compact: true,
      );
    }),
    'aspect_ratio': ControlButton(
      icon: Icons.fit_screen,
      onPressed: () => controller.toggleVideoFit(),
      onLongPress: controller.resetVideoFit,
      tooltip: context.l10n.aspectRatio,
      compact: true,
    ),
    'external_player': ControlButton(
      icon: Icons.launch_rounded,
      onPressed: () => controller.launchExternalPlayer(),
      tooltip: context.l10n.externalPlayer,
      compact: true,
    ),
    'watch_together': Obx(() {
      if (!Get.isRegistered<WatchiumService>()) {
        return ControlButton(
          icon: Icons.people_outline_rounded,
          onPressed: () {},
          tooltip: context.l10n.watchTogether,
          compact: true,
        );
      }
      final watchium = Get.find<WatchiumService>();
      final inRoom = watchium.inRoom.value;
      final unread = watchium.unreadChatCount.value;
      return Stack(
        clipBehavior: Clip.none,
        children: [
          ControlButton(
            icon: inRoom
                ? Icons.people_rounded
                : Icons.people_outline_rounded,
            onPressed: () {
              if (inRoom) {
                watchium.isPartyPaneOpened.value =
                    !watchium.isPartyPaneOpened.value;
              } else {
                controller.isWatchTogetherPaneOpened.value =
                    !controller.isWatchTogetherPaneOpened.value;
              }
            },
            tooltip: inRoom ? context.l10n.watchTogetherInRoom : context.l10n.watchTogether,
            compact: true,
          ),
          if (inRoom)
            Positioned(
              right: unread > 0 ? -3 : 1,
              top: unread > 0 ? -3 : 1,
              child: IgnorePointer(
                child: unread > 0
                    ? Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 4, vertical: 1),
                        constraints:
                            const BoxConstraints(minWidth: 16, minHeight: 16),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.white, width: 1.2),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          unread > 99 ? '99+' : '$unread',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            height: 1.0,
                          ),
                        ),
                      )
                    : Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white,
                            width: 1.5,
                          ),
                        ),
                      ),
              ),
            ),
        ],
      );
    }),
    'cast': ControlButton(
      icon: Icons.cast_rounded,
      onPressed: () => CastDeviceDialog.show(context, controller),
      tooltip: context.l10n.castToDevice,
      compact: true,
    ),
    'clip_tools': PlayerClipToolsPill(
      controller: controller,
      height: 36,
      borderRadius: 18,
    ),
    'clip_in': Obx(() => ControlButton(
          icon: Icons.first_page_rounded,
          onPressed: controller.markClipIn,
          tooltip: 'Clip IN (${playerClipInShortLabel(controller)})',
          compact: true,
        )),
    'clip_out': Obx(() => ControlButton(
          icon: Icons.last_page_rounded,
          onPressed: controller.markClipOut,
          tooltip: 'Clip OUT (${playerClipOutShortLabel(controller)})',
          compact: true,
        )),
    'clip_save': ControlButton(
      icon: Icons.content_cut_rounded,
      onPressed: () => controller.openClipDialog(context),
      tooltip: 'Save Clip (FFmpeg)',
      compact: true,
    ),
    'ytdlp_download': ControlButton(
      icon: Icons.download_rounded,
      onPressed: () =>
          controller.downloadCurrentEpisodeWithYtDlp(context: context),
      onLongPress: () => YtDlpDownloadsPanel.show(context),
      tooltip: 'AnymeZ Downloader',
      compact: true,
    ),
    'provider_switch': Obx(() => ControlButton(
          icon: Icons.swap_horiz_rounded,
          onPressed: () => openPlayerProviderSheet(context, controller),
          tooltip: 'Switch Provider (${playerProviderShortLabel(controller)})',
          compact: true,
        )),
    'server_toggle': Obx(() => ControlButton(
          icon: Icons.dns_rounded,
          onPressed: () => handlePlayerServerQuickToggle(controller),
          onLongPress: () {
            controller.showControls.value = true;
            controller.isSourcePaneOpened.value = true;
          },
          tooltip:
              'Server (${playerServerShortLabel(controller)}) — Tap: toggle • Long-press: all',
          compact: true,
        )),
    'lock': ControlButton(
      icon: Icons.lock_rounded,
      onPressed: () => controller.isLocked.value = true,
      tooltip: context.l10n.lockControls,
      compact: true,
    ),
    'pip': ControlButton(
      icon: Icons.picture_in_picture_rounded,
      onPressed: () => controller.enterPip(),
      tooltip: context.l10n.pictureInPicture,
      compact: true,
    ),
    'airplay': ControlButton(
      icon: Icons.airplay_rounded,
      onPressed: () => controller.showAirPlayPicker(),
      tooltip: 'AirPlay',
      compact: true,
    ),
    'settings': ControlButton(
      icon: Icons.settings_rounded,
      onPressed: () {
        if (controller.isPreview) return;
        controller.isSettingsPaneOpened.value =
            !controller.isSettingsPaneOpened.value;
      },
      tooltip: context.l10n.labelSettings,
      compact: true,
    ),
    'comments': ControlButton(
      icon: Icons.forum_rounded,
      onPressed: () {
        if (controller.isPreview) return;
        controller.isCommentsPaneOpened.value =
            !controller.isCommentsPaneOpened.value;
      },
      tooltip: context.l10n.comments,
      compact: true,
    ),
    'autoplay_next': Obx(() {
      final enabled = controller.settings.autoPlayNextEpisode;
      return ControlButton(
        icon: enabled
            ? Icons.play_circle_filled_rounded
            : Icons.play_circle_outline_rounded,
        onPressed: () {
          controller.settings.autoPlayNextEpisode =
              !controller.settings.autoPlayNextEpisode;
        },
        tooltip: context.l10n.autoPlayNextEpisode,
        compact: true,
      );
    }),
  };
}

bool isPlayerControlButtonEnabled(String id, PlayerController controller) {
  if (!shouldDisplayPlayerControl(id, controller)) return false;
  final config = readPlayerControlConfig();
  final hiddenIds =
      (config['hiddenButtonIds'] as List<dynamic>?)?.cast<String>() ?? [];
  if (hiddenIds.contains(id)) return false;
  final buttonConfigs =
      (config['buttonConfigs'] as Map<String, dynamic>?) ?? {};
  final entry = buttonConfigs[id] as Map<String, dynamic>?;
  if (entry != null && entry['visible'] == false) return false;
  return true;
}

bool shouldDisplayPlayerControl(String id, PlayerController controller) {
  if (id == 'orientation' && !(Platform.isAndroid || Platform.isIOS)) {
    return false;
  }
  if (id == 'pip' && !(Platform.isAndroid || Platform.isIOS)) {
    return false;
  }
  if (id == 'airplay' && (!Platform.isIOS || !controller.isNativePlayer)) {
    return false;
  }
  if (id == 'shaders' && controller.isNativePlayer) {
    return false;
  }
  if (id == 'sync_subs' && controller.isNativePlayer) {
    return false;
  }
  if (id == 'watch_together' && controller.isOffline.value) {
    return false;
  }
  if (id == 'torrent' && !controller.isTorrentStream.value) {
    return false;
  }
  if (id == 'chapters' && controller.chapters.isEmpty && controller.skipSegments.isEmpty) {
    return false;
  }
  if (id == 'comments' &&
      (controller.isOffline.value ||
          !MediaCommentsPanel.supportsComments(controller.anilistData))) {
    return false;
  }
  if (id == 'screenshot' && controller.isNativePlayer) {
    return false;
  }
  if ((id == 'clip_tools' ||
          id == 'clip_in' ||
          id == 'clip_out' ||
          id == 'clip_save' ||
          id == 'ytdlp_download') &&
      !Platform.isWindows) {
    return false;
  }
  if (id == 'provider_switch') {
    if (controller.isOffline.value ||
        controller.isPreview ||
        LocalLibraryPaths.isLocalMediaId(controller.anilistData.id)) {
      return false;
    }
    if (!Get.isRegistered<SourceController>() ||
        Get.find<SourceController>().installedExtensions.isEmpty) {
      return false;
    }
  }
  if (id == 'server_toggle') {
    if (controller.isOffline.value ||
        controller.isPreview ||
        LocalLibraryPaths.isLocalMediaId(controller.anilistData.id) ||
        controller.episodeTracks.isEmpty) {
      return false;
    }
  }
  return true;
}
