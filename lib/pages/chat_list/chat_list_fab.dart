import 'package:material_ui/material_ui.dart';

import 'package:extera_next/generated/l10n/l10n.dart';
import 'package:extera_next/pages/chat_list/chat_list.dart';
import 'package:extera_next/pages/chat_list/start_chat_fab.dart';
import 'package:extera_next/widgets/matrix.dart';

/// Floating action button of the chat list. With bottom navigation actions the
/// "new chat" action lives in the app bar, so the button is contextual: it only
/// offers to mark all chats as read on the unread tab.
class ChatListFab extends StatelessWidget {
  final ChatListController controller;
  final bool extended;

  const ChatListFab(this.controller, {this.extended = false, super.key});

  @override
  Widget build(BuildContext context) {
    if (!controller.newChatInAppBar) return StartChatFab(extended: extended);
    if (controller.activeFilter != ActiveFilter.unread) {
      return const SizedBox.shrink();
    }

    final client = Matrix.of(context).client;
    return StreamBuilder(
      stream: client.onSync.stream,
      builder: (context, _) {
        if (!client.rooms.any((room) => room.isUnread)) {
          return const SizedBox.shrink();
        }
        return FloatingActionButton(
          heroTag: 'mark_all_read_fab',
          tooltip: L10n.of(context).markAllAsRead,
          onPressed: controller.markAllAsRead,
          child: const Icon(Icons.done_all),
        );
      },
    );
  }
}
