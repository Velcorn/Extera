import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:extera_next/pages/settings/search/settings_search_anchor.dart';

void main() {
  testWidgets('a settings search target scrolls the matching row into view', (
    tester,
  ) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SettingsSearchTarget(
            anchor: 'target',
            child: SingleChildScrollView(
              controller: scroll,
              child: const Column(
                children: [
                  SizedBox(height: 900),
                  SettingsSearchAnchor(
                    id: 'target',
                    child: ListTile(title: Text('Matching row')),
                  ),
                  SizedBox(height: 300),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(scroll.offset, greaterThan(0));
    expect(find.text('Matching row').hitTestable(), findsOneWidget);
  });
}
