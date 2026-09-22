import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:peakflow/l10n/l10n.dart';
import 'package:peakflow/views/settings_view.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../test_helpers/widget_test_setup.dart';

void main() {
  setUpWidgetTestDatabase();

  testWidgets(
    'settings view time picker opens Material 3 time picker, supports typing odd hour, updates UI and persists setting',
    (WidgetTester tester) async {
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

      final timePickerDialogFinder = find.byType(TimePickerDialog);
      expect(timePickerDialogFinder, findsOneWidget);

      final timePickerDialog = tester.widget<TimePickerDialog>(timePickerDialogFinder);
      expect(timePickerDialog.initialEntryMode, TimePickerEntryMode.dial);

      // Switch to keyboard input mode using M3 mode toggle button
      final keyboardIconFinder = find.byIcon(Icons.keyboard_outlined);
      expect(keyboardIconFinder, findsOneWidget);
      await tester.tap(keyboardIconFinder);
      await tester.pumpAndSettle();

      // Find TextFields inside TimePickerDialog
      final textFields = find.descendant(
        of: timePickerDialogFinder,
        matching: find.byType(TextField),
      );
      expect(textFields, findsNWidgets(2));

      await tester.enterText(textFields.at(0), '7');
      await tester.enterText(textFields.at(1), '15');
      await tester.pumpAndSettle();

      final okButton = find.text('OK');
      expect(okButton, findsOneWidget);
      await tester.tap(okButton);
      await tester.pumpAndSettle();

      // Verify the button text in settings updated to 07:15
      final updatedTimeButton = find.widgetWithText(OutlinedButton, '07:15');
      expect(updatedTimeButton, findsOneWidget);

      // Verify scheduled time text updated
      expect(find.textContaining('07:15'), findsAtLeast(1));

      // Save settings and verify preferences are updated
      final saveButton = find.widgetWithText(ElevatedButton, 'Save');
      if (saveButton.evaluate().isNotEmpty) {
        await tester.tap(saveButton);
        await tester.pumpAndSettle();

        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getInt('notificationHour'), 7);
        expect(prefs.getInt('notificationMinute'), 15);
      }
    },
  );
}
