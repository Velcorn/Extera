import 'package:material_ui/material_ui.dart';

import 'package:extera_next/generated/l10n/l10n.dart';
import 'package:extera_next/widgets/matrix.dart';

class ChatDraftBadge extends StatelessWidget {
  final String roomId;

  const ChatDraftBadge(this.roomId, {super.key});

  @override
  Widget build(BuildContext context) {
    final drafts = Matrix.of(context).chatDrafts;
    return ListenableBuilder(
      listenable: drafts,
      builder: (context, _) {
        if (!drafts.hasDraft(roomId)) return const SizedBox.shrink();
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
