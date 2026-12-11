import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:extera_next/generated/l10n/l10n.dart';
import 'package:extera_next/widgets/adaptive_dialogs/show_ok_cancel_alert_dialog.dart';

Future<void> addAccount(BuildContext context) async {
  final l10n = L10n.of(context);
  final consent = await showOkCancelAlertDialog(
    context: context,
    title: l10n.addAccount,
    message: l10n.enableMultiAccounts,
    okLabel: l10n.next,
    cancelLabel: l10n.cancel,
  );
  if (consent == OkCancelResult.ok && context.mounted) {
    context.go('/addaccount/sign_in');
  }
}
