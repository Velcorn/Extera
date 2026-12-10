import 'package:material_ui/material_ui.dart';
import 'package:matrix/matrix.dart';

import 'package:extera_next/config/app_settings.dart';
import 'package:extera_next/widgets/adaptive_dialogs/set_status_dialog.dart';
import 'package:extera_next/widgets/future_loading_snackbar.dart';
import 'package:extera_next/widgets/matrix.dart';

/// Asks for a new presence and status message and sets them for the active
/// account.
Future<void> setOwnStatus(BuildContext context) async {
  final client = Matrix.of(context).client;
  final currentPresence = await client.fetchCurrentPresence(client.userID!);
  if (!context.mounted) return;
  final input = await showStatusInputDialog(
    useRootNavigator: false,
    context: context,
    initialText: currentPresence.statusMsg,
    initialPresence: currentPresence.presence,
  );
  if (input == null || !context.mounted) return;
  await showFutureLoadingSnackbar(
    context: context,
    future: () async {
      client.syncPresence = input.$1;
      AppSettings.presenceStatus.setItem(input.$1.name);
      await client.setPresence(client.userID!, input.$1, statusMsg: input.$2);
    },
  );
}
