import 'dart:io';

import 'package:anymex/screens/anime/watch/controls/widgets/player_control_buttons.dart';
import 'package:anymex/widgets/anymex_widgets/anymex_popup_menu.dart';
import 'package:anymex/widgets/anymex_widgets/anymex_section_builder.dart';
import 'package:anymex/widgets/anymex_widgets/anymex_text.dart';
import 'package:anymex/widgets/common/anymex_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AnymeZExtrasSettingsSection extends StatelessWidget {
  final bool isEmbedded;

  const AnymeZExtrasSettingsSection({
    super.key,
    this.isEmbedded = false,
  });

  static const _items = [
    (
      id: 'clip_tools',
      title: 'Clip Tools',
      subtitle: 'Unified IN / OUT / Cut pill for FFmpeg clips',
      icon: Icons.content_cut_rounded,
      windowsOnly: true,
    ),
    (
      id: 'ytdlp_download',
      title: 'AnymeZ Downloader',
      subtitle: 'Download current episode (long-press for queue)',
      icon: Icons.download_rounded,
      windowsOnly: true,
    ),
    (
      id: 'provider_switch',
      title: 'Switch Provider',
      subtitle: 'Quickly switch extension source mid-episode',
      icon: Icons.swap_horiz_rounded,
      windowsOnly: false,
    ),
    (
      id: 'server_toggle',
      title: 'Quick Server Toggle',
      subtitle: 'Tap to swap Default/Backup, long-press for all servers',
      icon: Icons.dns_rounded,
      windowsOnly: false,
    ),
  ];

  static const _slotOptions = [
    (value: 'hidden', label: 'Hidden', icon: Icons.visibility_off_rounded),
    (value: 'top', label: 'Top', icon: Icons.vertical_align_top_rounded),
    (value: 'left', label: 'Left', icon: Icons.align_horizontal_left_rounded),
    (value: 'right', label: 'Right', icon: Icons.align_horizontal_right_rounded),
    (value: 'popup', label: 'Menu', icon: Icons.more_horiz_rounded),
  ];

  String _slotLabel(String slot) {
    for (final opt in _slotOptions) {
      if (opt.value == slot) return opt.label;
    }
    return 'Hidden';
  }

  @override
  Widget build(BuildContext context) {
    final visibleItems = _items
        .where((item) => !item.windowsOnly || Platform.isWindows)
        .toList();

    return Obx(() {
      playerControlsConfigRevision.value;
      final colors = Theme.of(context).colorScheme;
      final allShown =
          visibleItems.every((item) => isAnymeZPlayerControlShown(item.id));

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
            child: Row(
              children: [
                Expanded(
                  child: AnymeXText(
                    'Pick where each button shows on any player theme:',
                    size: 12,
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () {
                    final next = !allShown;
                    for (final item in visibleItems) {
                      setAnymeZPlayerControlShown(item.id, next);
                    }
                  },
                  child: Text(allShown ? 'Hide all' : 'Show all'),
                ),
              ],
            ),
          ),
          for (final item in visibleItems)
            Builder(builder: (context) {
              final currentSlot = getPlayerControlSlot(item.id);
              final isShown = currentSlot != 'hidden';

              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: colors.surfaceContainer.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isShown
                        ? colors.primary.withValues(alpha: 0.35)
                        : colors.outline.withValues(alpha: 0.14),
                    width: 0.8,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: isShown
                            ? colors.primary.withValues(alpha: 0.16)
                            : colors.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        item.icon,
                        size: 18,
                        color: isShown ? colors.primary : colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AnymeXText(
                            item.title,
                            variant: TextVariant.semiBold,
                            size: 13.5,
                          ),
                          const SizedBox(height: 2),
                          AnymeXText(
                            item.subtitle,
                            size: 11.5,
                            color: colors.onSurfaceVariant,
                            maxLines: 2,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    AnymeXPopupMenuButton<String>(
                      items: [
                        for (final opt in _slotOptions)
                          AnymeXMenuItem<String>(
                            value: opt.value,
                            title: opt.label,
                            leadingIcon: opt.icon,
                          ),
                      ],
                      onSelected: (value) {
                        if (value != null) {
                          setPlayerControlSlot(item.id, value);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: isShown
                              ? colors.primary.withValues(alpha: 0.18)
                              : colors.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isShown
                                ? colors.primary.withValues(alpha: 0.45)
                                : colors.outline.withValues(alpha: 0.25),
                            width: 0.8,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AnymeXText(
                              _slotLabel(currentSlot),
                              size: 12,
                              variant: TextVariant.semiBold,
                              color: isShown
                                  ? colors.primary
                                  : colors.onSurfaceVariant,
                            ),
                            const SizedBox(width: 2),
                            Icon(
                              Icons.arrow_drop_down_rounded,
                              size: 18,
                              color: isShown
                                  ? colors.primary
                                  : colors.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
            child: AnymeXText(
              'Tip: For exact drag-and-drop ordering, open Controls & Gestures → Player Controls.',
              size: 11,
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      );
    });
  }
}

class SettingsAnymeZExtrasPage extends StatelessWidget {
  const SettingsAnymeZExtrasPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AnymeXScaffold(
      showHeader: true,
      headerTitle: 'AnymeZ Extras',
      body: Builder(
        builder: (ctx) => SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            16.0,
            AnymeXHeaderScope.of(ctx),
            16.0,
            30.0,
          ),
          child: const AnymeXSectionBuilder(
            title: 'Player Bar Buttons',
            children: [
              AnymeZExtrasSettingsSection(),
            ],
          ),
        ),
      ),
    );
  }
}
