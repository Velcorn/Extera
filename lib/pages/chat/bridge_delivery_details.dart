import 'package:material_ui/material_ui.dart';
import 'package:matrix/matrix.dart';

import 'package:extera_next/generated/l10n/l10n.dart';

class BridgeDeliveryDetails extends StatelessWidget {
  final Event delivery;

  const BridgeDeliveryDetails(this.delivery, {super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final content = delivery.content;
    final status = content.tryGet<String>('status');
    final delivered =
        content.tryGetList<String>('delivered_to_users')?.isNotEmpty ?? false;
    final label = switch (status) {
      'SUCCESS' when delivered => l10n.bridgeDelivered,
      'SUCCESS' => l10n.bridgeSent,
      'PENDING' => l10n.bridgePending,
      'FAIL_RETRIABLE' => l10n.bridgeRetryableFailure,
      'FAIL_PERMANENT' => l10n.messageSendFailed,
      _ => status,
    };

    return ListTile(
      leading: const Icon(Icons.sync_alt),
      title: Text(l10n.bridgeDelivery),
      subtitle: Text(
        [
          label,
          content.tryGet<String>('message'),
          content.tryGet<String>('reason'),
          content.tryGet<String>('network'),
          delivery.senderId,
        ].nonNulls.where((part) => part.trim().isNotEmpty).join('\n'),
      ),
    );
  }
}
