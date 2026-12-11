import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ChatDrafts extends ChangeNotifier {
  final SharedPreferences _preferences;
  final _pending = <String, String>{};
  final _timers = <String, Timer>{};

  ChatDrafts(this._preferences);

  String? textFor(String roomId) =>
      _pending[roomId] ?? _preferences.getString('draft_$roomId');

  bool hasDraft(String roomId) => textFor(roomId)?.trim().isNotEmpty ?? false;

  void update(String roomId, String text) {
    final hadDraft = hasDraft(roomId);
    _pending[roomId] = text;
    _timers[roomId]?.cancel();
    _timers[roomId] = Timer(
      const Duration(milliseconds: 500),
      () => _persist(roomId),
    );
    if (hadDraft != hasDraft(roomId)) notifyListeners();
  }

  void _persist(String roomId) {
    _timers.remove(roomId)?.cancel();
    final text = _pending.remove(roomId);
    if (text == null) return;
    final key = 'draft_$roomId';
    unawaited(
      text.isEmpty
          ? _preferences.remove(key)
          : _preferences.setString(key, text),
    );
  }

  @override
  void dispose() {
    for (final roomId in _pending.keys.toList()) {
      _persist(roomId);
    }
    super.dispose();
  }
}
