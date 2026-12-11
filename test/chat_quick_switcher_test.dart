import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:extera_next/config/app_settings.dart';
import 'package:extera_next/config/themes.dart';
import 'package:extera_next/generated/l10n/l10n.dart';
import 'package:extera_next/pages/chat_list/quick_switcher/chat_quick_switcher.dart';

const _capture = bool.fromEnvironment('VEXTERA_CAPTURE_SCREENSHOTS');
const _screenshotKey = ValueKey('quick-switcher-screenshot');

Future<void> _loadScreenshotFonts() async {
  for (final (family, asset) in [
    ('Roboto', 'assets/font/RobotoVariable.ttf'),
    ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
  ]) {
    await (FontLoader(family)..addFont(rootBundle.load(asset))).load();
  }
}

Future<void> _saveScreenshot(WidgetTester tester) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_screenshotKey),
  );
  await tester.runAsync(() async {
    final image = await boundary.toImage();
    try {
      final data = (await image.toByteData(format: ui.ImageByteFormat.png))!;
      final output = File('.screens/ctrlk.png');
      await output.parent.create(recursive: true);
      await output.writeAsBytes(data.buffer.asUint8List());
    } finally {
      image.dispose();
    }
  });
}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await AppSettings.init(loadWebConfigFile: false);
    if (_capture) await _loadScreenshotFonts();
  });

  testWidgets('filters, orders and opens rooms in the app dark theme', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(900, 610));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final rooms = [
      QuickSwitchRoom(
        id: 'release',
        name: 'Release notes',
        lastActivity: DateTime.utc(2026, 12, 11, 12),
      ),
      QuickSwitchRoom(
        id: 'weekend',
        name: 'Weekend plans',
        bridgeLabel: 'WhatsApp',
        unreadCount: 2,
        lastActivity: DateTime.utc(2026, 12, 11, 9),
      ),
      QuickSwitchRoom(
        id: 'design',
        name: 'Design studio',
        bridgeLabel: 'Telegram',
        unreadCount: 7,
        lastActivity: DateTime.utc(2026, 12, 11, 10),
      ),
      QuickSwitchRoom(
        id: 'matrix',
        name: 'Matrix community',
        unreadCount: 1,
        lastActivity: DateTime.utc(2026, 12, 10),
      ),
      QuickSwitchRoom(
        id: 'archive',
        name: 'Reading group',
        bridgeLabel: 'Signal',
        lastActivity: DateTime.utc(2026, 12, 9),
      ),
    ];
    String? opened;
    var closed = false;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: L10n.localizationsDelegates,
        supportedLocales: L10n.supportedLocales,
        locale: const Locale('en'),
        home: Builder(
          builder: (context) => Theme(
            data: FluffyThemes.buildTheme(context, Brightness.dark),
            child: RepaintBoundary(
              key: _screenshotKey,
              child: Scaffold(
                body: ChatQuickSwitcher(
                  rooms: rooms,
                  onOpen: (room) => opened = room.id,
                  onClose: () => closed = true,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Jump to chat...'), findsOneWidget);
    expect(find.text('Telegram'), findsOneWidget);
    expect(find.text('7'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Design studio')).dy,
      lessThan(tester.getTopLeft(find.text('Release notes')).dy),
    );
    if (_capture) await _saveScreenshot(tester);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(opened, 'weekend');

    await tester.enterText(find.byType(TextField), 'dsgn tel');
    await tester.pumpAndSettle();
    expect(find.text('Weekend plans'), findsNothing);
    expect(find.text('Design studio'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(opened, 'design');

    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('No rooms found…'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(opened, 'design');

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    expect(closed, isTrue);
  });
}
