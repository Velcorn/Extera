import 'package:matrix/matrix.dart';

const _protocolNames = {
  'telegram': 'Telegram',
  'whatsapp': 'WhatsApp',
  'signal': 'Signal',
  'discord': 'Discord',
  'instagram': 'Instagram',
  'facebook': 'Facebook',
  'messenger': 'Messenger',
  'gmessages': 'Google Messages',
  'gvoice': 'Google Voice',
  'googlechat': 'Google Chat',
  'slack': 'Slack',
  'linkedin': 'LinkedIn',
  'twitter': 'X',
  'bluesky': 'Bluesky',
  'imessage': 'iMessage',
  'irc': 'IRC',
};

extension RoomBridge on Room {
  Iterable<StrippedStateEvent> get bridgeInfo sync* {
    for (final type in ['m.bridge', 'uk.half-shot.bridge']) {
      for (final event
          in states[type]?.values ?? const <StrippedStateEvent>[]) {
        if (event is! Event || !event.redacted) yield event;
      }
    }
  }

  Set<String> get bridgeBots => {
    for (final event in bridgeInfo)
      if (event.content.tryGet<String>('bridgebot') case final String bot) bot,
  };

  String? get bridgeLabel {
    for (final event in bridgeInfo) {
      final protocol = event.content.tryGetMap<String, Object?>('protocol');
      final id = protocol?.tryGet<String>('id')?.trim() ?? '';
      final name = protocol?.tryGet<String>('displayname')?.trim() ?? '';
      if (name.isNotEmpty) return name;
      if (id.isNotEmpty) return _protocolNames[id.toLowerCase()] ?? id;
    }
    return null;
  }
}
