import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xy_sk120_control/app/app.dart';
import 'package:xy_sk120_control/app/router.dart';
import 'package:xy_sk120_control/application/providers.dart';
import 'package:xy_sk120_control/data/repositories/in_memory_repository.dart';
import 'package:xy_sk120_control/domain/services/power_device.dart';

import 'support/test_power_device.dart';

// 900x800 keeps the app in the non-mobile desktop layout while avoiding the
// wide-rail header overflow caused by the test environment's fallback font.
Future<void> pumpDesktopApp(WidgetTester tester) async {
  tester.view.physicalSize = const Size(900, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        powerDeviceServiceProvider.overrideWithValue(
          PowerDeviceService(TestPowerDevice()),
        ),
        localRepositoryProvider.overrideWithValue(InMemoryRepository()),
      ],
      child: const XYSk120App(),
    ),
  );
  await tester.pumpAndSettle();
  // The global router keeps state across tests; normalize the start location.
  appRouter.go('/control');
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('desktop: back button from /settings/ble returns to /settings', (
    tester,
  ) async {
    await pumpDesktopApp(tester);

    // From control page, open settings via the header icon button
    // (the rail destination icon would be ambiguous).
    await tester.tap(find.widgetWithIcon(IconButton, Icons.settings_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);

    // Open the BLE devices sub-page.
    await tester.tap(find.text('BLE Devices'));
    await tester.pumpAndSettle();
    expect(find.text('Nearby devices'), findsOneWidget);

    // Tap the in-app back arrow.
    final backButton = find.byIcon(Icons.arrow_back_rounded);
    expect(backButton, findsOneWidget);
    await tester.tap(backButton);
    await tester.pumpAndSettle();

    // We should be back on the settings root page.
    expect(find.text('运行模式'), findsOneWidget);
  });

  testWidgets('desktop: /monitor/history offers a way back to /monitor', (
    tester,
  ) async {
    await pumpDesktopApp(tester);

    // Navigate straight to the sub-page (covers the deep-link case where
    // nothing sits beneath it in the branch stack).
    appRouter.go('/monitor/history');
    await tester.pumpAndSettle();
    expect(find.text('输出历史'), findsOneWidget);

    // A back control must exist on desktop where no system back exists.
    final backButton = find.byIcon(Icons.arrow_back_rounded);
    expect(
      backButton,
      findsOneWidget,
      reason: 'desktop sub-page must offer an explicit back control',
    );
    await tester.tap(backButton);
    await tester.pumpAndSettle();

    expect(find.text('Real-time Monitor'), findsOneWidget);
  });

  testWidgets('desktop: back from /settings/logs returns to /settings', (
    tester,
  ) async {
    await pumpDesktopApp(tester);

    // Navigate straight to the log page (also covers the deep-link case).
    appRouter.go('/settings/logs');
    await tester.pumpAndSettle();
    expect(find.text('通信日志'), findsOneWidget);

    final backButton = find.byIcon(Icons.arrow_back_rounded);
    expect(backButton, findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();
    expect(find.text('运行模式'), findsOneWidget);
  });
}
