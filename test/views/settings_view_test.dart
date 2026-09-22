import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:peakflow/l10n/l10n.dart';
import 'package:peakflow/views/settings_view.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../test_helpers/widget_test_setup.dart';

void main() {
  setUpWidgetTestDatabase();

  testWidgets('settings view time picker opens Material 3 time picker and allows picking time', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'notificationHour': 8,
      'notificationMinute': 0,
    });

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: SettingsView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final reminderTimeButton = find.widgetWithText(OutlinedButton, '08:00');
    expect(reminderTimeButton, findsOneWidget);

    await tester.scrollUntilVisible(
      reminderTimeButton,
      500,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    await tester.tap(reminderTimeButton);
    await tester.pumpAndSettle();

    expect(find.byType(TimePickerDialog), findsOneWidget);

    final entryModeIconButton = find.byIcon(Icons.keyboard_outlined);
    if (entryModeIconButton.evaluate().isNotEmpty) {
      await tester.tap(entryModeIconButton);
      await tester.pumpAndSettle();
    }

    final okButton = find.text('OK');
    expect(okButton, findsOneWidget);
    await tester.tap(okButton);
    await tester.pumpAndSettle();
  });
}
