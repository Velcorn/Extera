import 'package:material_ui/material_ui.dart';
import 'package:matrix/matrix.dart';

import 'package:extera_next/generated/l10n/l10n.dart';
import 'package:extera_next/widgets/matrix.dart';

class ChatDraftBadge extends StatelessWidget {
  final Room room;

  const ChatDraftBadge(this.room, {super.key});

  @override
  Widget build(BuildContext context) {
    final userId = room.client.userID;
    if (userId == null) return const SizedBox.shrink();
    final drafts = Matrix.of(context).chatDrafts;
    return ListenableBuilder(
      listenable: drafts,
      builder: (context, _) {
        if (!drafts.hasDraft(userId, room.id)) return const SizedBox.shrink();
        final theme = Theme.of(context);
        return Padding(
          padding: const EdgeInsetsDirectional.only(end: 5),
          child: Text(
            L10n.of(context).chatDraft,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.tertiary,
              fontWeight: FontWeight.w600,
            ),
          ),
        );
      },
    );
  }
}
