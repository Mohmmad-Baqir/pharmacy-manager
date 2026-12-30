// Pictures for the README and docs/showcase.md, taken from the real screens
// with made-up data. Run it again after a screen changes:
//
//   flutter test tool/showcase_pictures.dart
//
// The frames of the short film are joined by tool/make_film.py.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmacy_manager/ui/theme/app_theme.dart';

import '../test/support/fake_scanner.dart';
import 'picture_support.dart';

const _english = ThemePrefs(locale: Locale('en'));
const _englishDark = ThemePrefs(locale: Locale('en'), mode: ThemeMode.dark);

void main() {
  setUpAll(() async {
    outputFolder = '../docs/images/showcase';
    await loadFonts();
  });

  pictures('PC, English', (t) async {
    await openPharmacy(t, pcSize, prefs: _english);
    for (final i in [0, 1, 2]) {
      await t.tap(commonItems().at(i));
      await settle(t);
    }
    await tapKey(t, 'cash-25000');
    await savePicture(t, 'sell-pc');
    await goTo(t, 'Medicines & stock');
    await savePicture(t, 'stock-pc');
  });

  pictures('PC, English, dark', (t) async {
    await openPharmacy(t, pcSize, prefs: _englishDark);
    await goTo(t, 'Today');
    await savePicture(t, 'today-pc-dark');
  });

  pictures('phone, Arabic', (t) async {
    useFakeScanner(); // shows the camera buttons
    await openPharmacy(t, phoneSize);
    await t.tap(commonItems().at(0));
    await settle(t);
    await t.tap(commonItems().at(1));
    await settle(t);
    await tapKey(t, 'cash-25000');
    await savePicture(t, 'sell-phone-ar');
    await tapKey(t, 'complete-sale');
    await t.pump(const Duration(seconds: 6));
    await settle(t);
    await savePicture(t, 'receipt-ar');
  });

  pictures('phone, English, dark', (t) async {
    useFakeScanner();
    await openPharmacy(t, phoneSize, prefs: _englishDark);
    await goTo(t, 'Reorder list');
    await savePicture(t, 'reorder-phone-dark');
  });

  pictures('film: one sale', (t) async {
    outputFolder = 'build/film';
    useFakeScanner();
    await openPharmacy(t, phoneSize, prefs: _english);
    var n = 0;
    Future<void> frame() => savePicture(t, 'film-${n++}');
    await frame();
    for (final i in [0, 1]) {
      await t.tap(commonItems().at(i));
      await settle(t);
      await frame();
    }
    await tapKey(t, 'cash-25000');
    await frame();
    await tapKey(t, 'complete-sale');
    await t.pump(const Duration(seconds: 6));
    await settle(t);
    await frame();
  });
}
