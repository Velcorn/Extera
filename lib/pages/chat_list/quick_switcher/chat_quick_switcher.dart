import 'package:flutter/services.dart';

import 'package:material_ui/material_ui.dart';

import 'package:extera_next/generated/l10n/l10n.dart';
import 'package:extera_next/utils/string_color.dart';
import 'package:extera_next/widgets/bridge_label.dart';

class QuickSwitchRoom {
  final String id;
  final String name;
  final String? bridgeLabel;
  final Widget? avatar;
  final int unreadCount;
  final bool markedUnread;
  final DateTime lastActivity;

  const QuickSwitchRoom({
    required this.id,
    required this.name,
    required this.lastActivity,
    this.bridgeLabel,
    this.avatar,
    this.unreadCount = 0,
    this.markedUnread = false,
  });

  bool get isUnread => unreadCount > 0 || markedUnread;
}

class ChatQuickSwitcher extends StatefulWidget {
  final List<QuickSwitchRoom> rooms;
  final ValueChanged<QuickSwitchRoom> onOpen;
  final VoidCallback onClose;

  const ChatQuickSwitcher({
    super.key,
    required this.rooms,
    required this.onOpen,
    required this.onClose,
  });

  @override
  State<ChatQuickSwitcher> createState() => _ChatQuickSwitcherState();
}

class _ChatQuickSwitcherState extends State<ChatQuickSwitcher> {
  static const _rowHeight = 58.0;
  final _scroll = ScrollController();
  List<QuickSwitchRoom> _matches = const [];
  String _query = '';
  int _selected = 0;

  @override
  void initState() {
    super.initState();
    _updateMatches();
  }

  @override
  void didUpdateWidget(covariant ChatQuickSwitcher oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.rooms != oldWidget.rooms) {
      final selectedId = _matches.isEmpty ? null : _matches[_selected].id;
      _updateMatches();
      final index = _matches.indexWhere((room) => room.id == selectedId);
      _selected = index < 0 ? 0 : index;
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  bool _matchesWord(String word, String text) {
    if (text.contains(word)) return true;
    var index = -1;
    for (final char in word.characters) {
      index = text.indexOf(char, index + 1);
      if (index == -1) return false;
    }
    return true;
  }

  int _compareRooms(QuickSwitchRoom a, QuickSwitchRoom b) {
    if (a.isUnread != b.isUnread) return a.isUnread ? -1 : 1;
    final byActivity = b.lastActivity.compareTo(a.lastActivity);
    return byActivity == 0 ? a.name.compareTo(b.name) : byActivity;
  }

  void _updateMatches() {
    final words = _query.trim().toLowerCase().split(RegExp(r'\s+'));
    _matches = widget.rooms.where((room) {
      final text = '${room.name} ${room.bridgeLabel ?? ''}'.toLowerCase();
      return words.every((word) => _matchesWord(word, text));
    }).toList()..sort(_compareRooms);
  }

  void _filter(String value) {
    setState(() {
      _query = value;
      _selected = 0;
      _updateMatches();
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _moveSelection(int step) {
    if (_matches.isEmpty) return;
    setState(() => _selected = (_selected + step) % _matches.length);
    if (!_scroll.hasClients) return;
    final position = _scroll.position;
    final rowTop = _selected * _rowHeight;
    final rowBottom = rowTop + _rowHeight;
    if (rowTop < position.pixels) {
      _scroll.jumpTo(rowTop);
    } else if (rowBottom > position.pixels + position.viewportDimension) {
      _scroll.jumpTo(
        (rowBottom - position.viewportDimension).clamp(
          0,
          position.maxScrollExtent,
        ),
      );
    }
  }

  void _openSelected() {
    if (_matches.isNotEmpty) widget.onOpen(_matches[_selected]);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = L10n.of(context);
    final colors = theme.colorScheme;

    return Dialog(
      alignment: Alignment.center,
      insetPadding: const EdgeInsets.all(20),
      backgroundColor: colors.surfaceContainerHigh,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      clipBehavior: Clip.antiAlias,
      constraints: const BoxConstraints(maxWidth: 560, maxHeight: 450),
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.arrowDown): () =>
              _moveSelection(1),
          const SingleActivator(LogicalKeyboardKey.arrowUp): () =>
              _moveSelection(-1),
          const SingleActivator(LogicalKeyboardKey.enter): _openSelected,
          const SingleActivator(LogicalKeyboardKey.numpadEnter): _openSelected,
          const SingleActivator(LogicalKeyboardKey.escape): widget.onClose,
        },
        child: SizedBox(
          width: 560,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
                child: TextField(
                  autofocus: true,
                  onChanged: _filter,
                  decoration: InputDecoration(
                    hintText: l10n.jumpToChat,
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: IconButton(
                      tooltip: l10n.close,
                      icon: const Icon(Icons.close, size: 20),
                      onPressed: widget.onClose,
                    ),
                    filled: true,
                    fillColor: colors.surfaceContainerLow,
                  ),
                ),
              ),
              if (_matches.isEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                  child: Text(l10n.noRoomsFound),
                )
              else
                Flexible(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                    child: ListView.builder(
                      controller: _scroll,
                      shrinkWrap: true,
                      itemExtent: _rowHeight,
                      itemCount: _matches.length,
                      itemBuilder: (context, index) {
                        final room = _matches[index];
                        return _QuickSwitchRow(
                          room: room,
                          selected: _selected == index,
                          onTap: () => widget.onOpen(room),
                        );
                      },
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickSwitchRow extends StatelessWidget {
  final QuickSwitchRoom room;
  final bool selected;
  final VoidCallback onTap;

  const _QuickSwitchRow({
    required this.room,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bridge = room.bridgeLabel;
    final initial = room.name.trim().characters.firstOrNull ?? '?';
    final avatarColors = room.name.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        selected: selected,
        selectedTileColor: theme.colorScheme.secondaryContainer,
        selectedColor: theme.colorScheme.onSecondaryContainer,
        onTap: onTap,
        leading:
            room.avatar ??
            CircleAvatar(
              radius: 17,
              backgroundColor: avatarColors.primaryContainer,
              foregroundColor: avatarColors.onPrimaryContainer,
              child: Text(initial.toUpperCase()),
            ),
        title: Row(
          children: [
            Flexible(
              child: Text(
                room.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (bridge != null) ...[
              const SizedBox(width: 8),
              BridgeLabel(bridge),
            ],
          ],
        ),
        trailing: room.isUnread
            ? Badge(
                backgroundColor: theme.colorScheme.primary,
                textColor: theme.colorScheme.onPrimary,
                label: room.unreadCount > 0
                    ? Text('${room.unreadCount}')
                    : null,
              )
            : null,
      ),
    );
  }
}
