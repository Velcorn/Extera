import 'package:badges/badges.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matrix/matrix.dart';

import 'package:extera_next/config/app_settings.dart';
import 'package:extera_next/config/themes.dart';
import 'package:extera_next/generated/l10n/l10n.dart';
import 'package:extera_next/pages/chat_list/chat_list.dart';
import 'package:extera_next/pages/chat_list/own_avatar.dart';
import 'package:extera_next/widgets/unread_rooms_badge.dart';
import '../../widgets/matrix.dart';

class ChatListLegacyBottomNavbar extends StatefulWidget {
  final ChatListController controller;

  const ChatListLegacyBottomNavbar(this.controller, {super.key});

  @override
  State<ChatListLegacyBottomNavbar> createState() =>
      _ChatListLegacyBottomNavbarState();
}

class _ChatListLegacyBottomNavbarState
    extends State<ChatListLegacyBottomNavbar> {
  ChatListController get _c => widget.controller;

  List<Room> spaces = [];
  Map<String, Room> spaceDelegateCandidates = {};

  @override
  void initState() {
    final client = Matrix.of(context).client;

    spaces = client.rooms.where((r) => r.isSpace).toList();
    for (final space in spaces) {
      for (final spaceChild in space.spaceChildren) {
        final roomId = spaceChild.roomId;
        if (roomId == null) continue;
        spaceDelegateCandidates[roomId] = space;
      }
    }

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final filters = [
      if (AppSettings.separateChatTypes.value)
        ActiveFilter.messages
      else
        ActiveFilter.allChats,
      if (AppSettings.separateChatTypes.value) ActiveFilter.groups,
      if (_c.showUnreadTab) ActiveFilter.unread,
      if (spaceDelegateCandidates.isNotEmpty &&
          !_c.bottomNavigationActions &&
          !_c.widget.displayNavigationRail &&
          !AppSettings.displayNavigationRail.value &&
          !FluffyThemes.isColumnMode(context))
        ActiveFilter.spaces,
      if (AppSettings.enablePeopleTab.value) ActiveFilter.people,
    ];

    final filterLambdas = {
      ActiveFilter.allChats: (Room room) => true,
      ActiveFilter.messages: (Room room) => room.isDirectChat,
      ActiveFilter.groups: (Room room) => !room.isDirectChat,
      ActiveFilter.unread: (Room room) => room.isUnread,
      ActiveFilter.spaces: (Room room) => false,
      ActiveFilter.people: (Room room) => false,
    };

    if (filters.length == 1 && !_c.bottomNavigationActions) {
      final filter = filters.single;
      return SizedBox(
        height: 64,
        child: Center(
          child: TextButton.icon(
            onPressed: () => _c.setActiveFilter(filter),
            icon: Icon(filter.toIconData(_c.activeFilter != filter)),
            label: Text(filter.toLocalizedString(context)),
          ),
        ),
      );
    }

    final selectedIndex = filters.indexOf(_c.activeFilter);
    return NavigationBar(
      height: 64,
      onDestinationSelected: (index) {
        if (index == filters.length) {
          _c.startSearchFromNavigation();
          return;
        }
        if (index == filters.length + 1) {
          context.go('/rooms/settings');
          return;
        }
        setState(() {
          _c.setActiveFilter(filters[index]);
        });
      },
      selectedIndex: selectedIndex < 0 ? 0 : selectedIndex,
      destinations: [
        ...filters.map((filter) {
          return NavigationDestination(
            selectedIcon: Icon(filter.toIconData(false)),
            icon: UnreadRoomsBadge(
              filter: filterLambdas[filter]!,
              badgePosition: BadgePosition.topEnd(),
              child: Icon(filter.toIconData(true)),
            ),
            label: filter.toLocalizedString(context),
            key: ValueKey(filter.name),
          );
        }),
        if (_c.bottomNavigationActions) ...[
          NavigationDestination(
            icon: const Icon(Icons.search_outlined),
            label: L10n.of(context).search,
          ),
          NavigationDestination(
            icon: const OwnAvatar(size: 24),
            label: L10n.of(context).settings,
          ),
        ],
      ],
    );
  }
}
