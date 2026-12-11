import 'package:matrix/matrix.dart';

import 'package:extera_next/utils/room_bridge.dart';

const bridgeDeliveryEventType = 'com.beeper.message_send_status';

Event? latestBridgeDeliveryStatus(Event message, Iterable<Event> timeline) {
  final bots = message.room.bridgeBots;
  final transactionId = message.transactionId;
  for (final event in timeline) {
    if (event.type != bridgeDeliveryEventType ||
        event.redacted ||
        (bots.isNotEmpty && !bots.contains(event.senderId))) {
      continue;
    }
    if (event.relationshipEventId == message.eventId ||
        (transactionId != null &&
            transactionId.isNotEmpty &&
            event.content.tryGet<String>('relates_to_txn_id') ==
                transactionId)) {
      return event;
    }
  }
  return null;
}
