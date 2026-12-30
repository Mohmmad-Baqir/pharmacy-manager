// Shared by the tools that take pictures of the real screens with made-up
// data: guide_pictures.dart and showcase_pictures.dart.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmacy_manager/bootstrap.dart';
import 'package:pharmacy_manager/data/dev/demo_seed.dart';
import 'package:pharmacy_manager/domain/sales/sale.dart';
import 'package:pharmacy_manager/ui/app.dart';
import 'package:pharmacy_manager/ui/theme/app_theme.dart';

import '../test/support/test_app.dart';

/// Where [savePicture] writes, from `app/`.
var outputFolder = '../docs/guide/images';
const phoneSize = Size(411, 820);
const pcSize = Size(1280, 760);

/// Tests draw text as boxes until the bundled fonts are loaded.
Future<void> loadFonts() async {
  final manifest =
      jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
  for (final f in manifest.cast<Map<String, dynamic>>()) {
    final loader = FontLoader(f['family'] as String);
    for (final x in f['fonts'] as List) {
      loader.addFont(rootBundle.load((x as Map)['asset'] as String));
    }
    await loader.load();
  }
  // Codes use the device's fixed-width font, which tests do not have.
  await (FontLoader(
        'monospace',
      )..addFont(rootBundle.load('assets/fonts/IBMPlexSansArabic-Regular.ttf')))
      .load();
}

final screenKey = GlobalKey();

Future<void> settle(WidgetTester t) async {
  await t.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 60)),
  );
  await t.pumpAndSettle();
}

Future<void> savePicture(WidgetTester t, String name) async {
  final box =
      screenKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  await t.runAsync(() async {
    final image = await box.toImage(pixelRatio: 1.5);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    final file = File('$outputFolder/$name.png');
    await file.parent.create(recursive: true);
    await file.writeAsBytes(png!.buffer.asUint8List());
  });
}

Future<void> tapKey(WidgetTester t, String key) async {
  final f = find.byKey(Key(key));
  await t.ensureVisible(f);
  await settle(t);
  await t.tap(f);
  await settle(t);
}

Future<void> typeInto(WidgetTester t, String key, String text) async {
  final f = find.byKey(Key(key));
  await t.ensureVisible(f);
  await t.enterText(f, text);
  FocusManager.instance.primaryFocus?.unfocus();
  await settle(t);
}

void setSize(WidgetTester t, Size size) {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
}

/// A made-up pharmacy that has been open for a while.
Future<AppServices> openPharmacy(
  WidgetTester t,
  Size size, {
  ThemePrefs prefs = const ThemePrefs(),
}) async {
  final english = prefs.locale.languageCode == 'en';
  setSize(t, size);
  final s = testServices();
  await t.runAsync(() async {
    await s.settings.write(
      'pharmacy_name',
      english ? 'Al-Shifa Pharmacy' : 'صيدلية الشفاء',
    );
    await seedDemoData(
      catalogue: s.catalogue,
      purchases: s.purchases,
      settings: s.settings,
      today: s.today,
      userId: s.userId,
      english: english,
    );
    final all = await s.catalogue.watchMedicines(today: s.today).first;
    final inStock = all.where((m) => !m.isOut).toList();
    final a = await s.sales.addCustomer(
      english ? 'Abu Ali' : 'أبو علي',
      phone: '07701234567',
    );
    final b = await s.sales.addCustomer(
      english ? 'Um Hussein' : 'أم حسين',
      phone: '07801234567',
    );
    for (final (i, m) in inStock.take(7).indexed) {
      final u = (await s.catalogue.units(m.id)).last;
      final customer = i == 2 ? a : (i == 4 ? b : null);
      await s.sales.commit(
        SaleDraft(
          lines: [
            CartLine(
              medicineId: m.id,
              nameAr: m.tradeNameAr,
              nameEn: m.tradeNameEn,
              strength: m.strength,
              unitId: u.id,
              unit: u.draft.saleUnit,
              qty: 1 + i % 3,
              price: m.priceIqd,
            ),
          ],
          payment: customer == null
              ? PaymentMethod.cash
              : PaymentMethod.account,
          customerId: customer?.id,
        ),
        userId: s.userId,
        today: s.today,
      );
    }
  });
  addTearDown(() async {
    await t.pumpWidget(const SizedBox.shrink());
    await t.pump(const Duration(seconds: 1));
    await t.runAsync(s.database.close);
  });
  await t.pumpWidget(
    RepaintBoundary(
      key: screenKey,
      child: PharmacyApp(services: s, initialPrefs: prefs),
    ),
  );
  await settle(t);
  return s;
}

/// Tests draw shadows as black outlines; pictures need the real ones.
void pictures(String name, Future<void> Function(WidgetTester t) body) =>
    testWidgets(name, (t) async {
      debugDisableShadows = false;
      try {
        await body(t);
      } finally {
        debugDisableShadows = true;
      }
    });

/// Opens a page from the menu.
Future<void> goTo(WidgetTester t, String title) async {
  if (t.view.physicalSize.width < 900) {
    t.state<ScaffoldState>(find.byType(Scaffold).first).openDrawer();
    await settle(t);
  }
  final item = find.widgetWithText(ListTile, title).first;
  await t.ensureVisible(item);
  await t.tap(item);
  await settle(t);
}

Finder commonItems() => find.byWidgetPredicate((w) {
  final k = w.key;
  return k is ValueKey<String> && k.value.startsWith('common-');
});
