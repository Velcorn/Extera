import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:extera_next/utils/chat_drafts.dart';

void main() {
  testWidgets('draft badges update immediately and honor persisted drafts', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'draft_older': 'Saved text'});
    final preferences = await SharedPreferences.getInstance();
    final drafts = ChatDrafts(preferences);
    addTearDown(drafts.dispose);

    expect(drafts.hasDraft('older'), isTrue);
    expect(drafts.hasDraft('newer'), isFalse);
    var changes = 0;
    drafts.addListener(() => changes++);

    drafts.update('newer', 'New draft');
    expect(drafts.hasDraft('newer'), isTrue);
    expect(changes, 1);
    await tester.pump(const Duration(milliseconds: 500));
    expect(preferences.getString('draft_newer'), 'New draft');

    drafts.update('newer', '');
    expect(drafts.hasDraft('newer'), isFalse);
    expect(changes, 2);
    await tester.pump(const Duration(milliseconds: 500));
    expect(preferences.containsKey('draft_newer'), isFalse);
  });
}
