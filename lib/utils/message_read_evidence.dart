import 'package:matrix/matrix.dart';

/// Projects receipt positions and direct interactions from a newest-first
/// timeline onto the sender's messages.
Set<String> readMessageIds(
  Iterable<Event> timeline, {
  required String senderId,
  required Set<String> receiptEventIds,
  String? verifiedPeerId,
}) {
  final ownMessages = <String>{};
  final readMessages = <String>{};
  var reachedReceipt = false;
  for (final event in timeline) {
    if (receiptEventIds.contains(event.eventId)) reachedReceipt = true;
    if (event.status != EventStatus.synced) continue;
    if (event.senderId == senderId) {
      ownMessages.add(event.eventId);
      if (reachedReceipt) readMessages.add(event.eventId);
      continue;
    }
    if (event.senderId != verifiedPeerId || event.redacted) continue;

    final target = switch (event.type) {
      EventTypes.Reaction
          when event.relationshipType == RelationshipTypes.reaction =>
        event.relationshipEventId,
      EventTypes.Message
          when event.relationshipType != RelationshipTypes.edit =>
        event.inReplyToEventId(includingFallback: false),
      _ => null,
    };
    if (target != null) readMessages.add(target);
  }
  return readMessages.intersection(ownMessages);
}
