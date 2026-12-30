// Pictures for the Arabic user guide (docs/guide), taken from the real
// screens with made-up data. Run it again after a screen changes:
//
//   flutter test tool/guide_pictures.dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmacy_manager/security/vault.dart';
import 'package:pharmacy_manager/ui/gate/app_gate.dart';
import 'package:pharmacy_manager/ui/theme/app_theme.dart';
import 'package:pharmacy_manager/ui/theme/prefs_store.dart';

import '../test/support/fake_scanner.dart';
import 'picture_support.dart';

void main() {
  setUpAll(loadFonts);

  pictures('activation', (t) async {
    useFakeScanner(); // shows the camera buttons
    setSize(t, phoneSize);
    final dir = await t.runAsync(
      () => Directory.systemTemp.createTemp('guide'),
    );
    final vault = Vault(dir!, fingerprint: () async => 'guide');
    await t.runAsync(vault.identity);
    await t.pumpWidget(
      RepaintBoundary(
        key: screenKey,
        child: AppGate(
          vault: vault,
          prefs: PrefsStore(File('${dir.path}/prefs.json')),
          initialPrefs: const ThemePrefs(),
        ),
      ),
    );
    for (var i = 0; i < 6; i++) {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 80)),
      );
      await t.pump(const Duration(milliseconds: 50));
    }
    await savePicture(t, 'activation');
    await t.runAsync(() => dir.delete(recursive: true));
  });

  pictures('phone', (t) async {
    useFakeScanner(); // shows the camera buttons
    await openPharmacy(t, phoneSize);
    await t.tap(commonItems().at(0));
    await settle(t);
    await t.tap(commonItems().at(1));
    await settle(t);
    await tapKey(t, 'cash-25000');
    await savePicture(t, 'sell-phone');
    await tapKey(t, 'complete-sale');
    await t.pump(const Duration(seconds: 6));
    await settle(t);
    await savePicture(t, 'receipt');
    await t.tap(find.text('إغلاق'));
    await settle(t);

    await goTo(t, 'اليوم');
    await savePicture(t, 'today');
    await goTo(t, 'المبيعات والمرتجعات');
    await t.tap(find.byIcon(Icons.receipt_outlined).at(2));
    await settle(t);
    await tapKey(t, 'return-items');
    await tapKey(t, 'ret-plus-0');
    await savePicture(t, 'return');
    await t.tap(find.text('إلغاء'));
    await settle(t);
    await t.tap(find.byType(BackButton));
    await settle(t);

    await goTo(t, 'الأدوية والمخزون');
    await savePicture(t, 'stock');
    await goTo(t, 'قائمة الانتهاء');
    await savePicture(t, 'expiry');
    await goTo(t, 'قائمة الطلب');
    await savePicture(t, 'reorder');
    await goTo(t, 'الحسابات');
    await tapKey(t, 'tab-customers');
    await t.tap(find.text('أبو علي'));
    await settle(t);
    await savePicture(t, 'customer');
    await t.tap(find.byType(BackButton));
    await settle(t);

    await goTo(t, 'الإعدادات');
    await t.dragUntilVisible(
      find.byKey(const Key('open-labels')),
      find.byType(ListView).last,
      const Offset(0, -300),
    );
    await tapKey(t, 'open-labels');
    await typeInto(t, 'label-medicine', 'أموكسيل');
    await typeInto(t, 'label-dose', 'كبسولة واحدة');
    await t.tap(find.text('ثلاث مرات في اليوم'));
    await tapKey(t, 'food-after');
    await typeInto(t, 'label-days', '7');
    await tapKey(t, 'label-print');
    await savePicture(t, 'label');
  });

  pictures('PC', (t) async {
    final s = await openPharmacy(t, pcSize);
    for (final i in [0, 1, 2]) {
      await t.tap(commonItems().at(i));
      await settle(t);
    }
    await tapKey(t, 'cash-25000');
    await savePicture(t, 'sell-pc');

    await goTo(t, 'استلام بضاعة');
    await t.tap(find.byKey(const Key('supplier-picker')));
    await settle(t);
    final supplier = (await t.runAsync(s.catalogue.suppliers))!.first;
    await t.tap(find.text(supplier.name).last);
    await settle(t);
    await typeInto(t, 'invoice-no', '1045');
    await tapKey(t, 'pick-medicine-0');
    await t.tap(
      find
          .descendant(
            of: find.byType(AlertDialog),
            matching: find.byType(ListTile),
          )
          .first,
    );
    await settle(t);
    await typeInto(t, 'qty-0', '10');
    await typeInto(t, 'bonus-0', '2');
    await typeInto(t, 'cost-0', '3000');
    await typeInto(t, 'batch-0', 'B2271');
    await tapKey(t, 'expiry-0');
    await t.tap(find.text('حسنًا'));
    await settle(t);
    await savePicture(t, 'receive');

    await goTo(t, 'المصاريف وإغلاق اليوم');
    final cash = (await t.runAsync(() => s.closes.summary(s.today)))!;
    await typeInto(t, 'counted-cash', '${cash.expectedCash.value - 500}');
    await savePicture(t, 'close');
  });
}
