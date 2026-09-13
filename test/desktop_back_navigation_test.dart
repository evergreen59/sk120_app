import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xy_sk120_control/app/app.dart';
import 'package:xy_sk120_control/app/router.dart';
import 'package:xy_sk120_control/application/providers.dart';
import 'package:xy_sk120_control/data/repositories/in_memory_repository.dart';
import 'package:xy_sk120_control/domain/models/device_models.dart';
import 'package:xy_sk120_control/domain/services/power_device.dart';

import 'support/test_power_device.dart';

const _connectedStatus = DeviceStatus(
  connectionState: DeviceConnectionState.connected,
  outputState: OutputState.off,
  cvccState: CvccState.cv,
  protectionStatus: ProtectionStatus.normal,
  voltageSet: 12,
  currentSet: 1.25,
  outputVoltage: 11.9,
  outputCurrent: 1.2,
  outputPower: 14.28,
  inputVoltage: 24,
  internalTemperature: 32,
);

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
          PowerDeviceService(TestPowerDevice(status: _connectedStatus)),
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

Future<void> tapBackButton(WidgetTester tester) async {
  final backButton = find.byIcon(Icons.chevron_left_rounded);
  expect(
    backButton,
    findsOneWidget,
    reason: 'desktop pages entered from Control must offer a back control',
  );
  await tester.tap(backButton);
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
    await tapBackButton(tester);

    // We should be back on the settings root page.
    expect(find.text('Settings'), findsOneWidget);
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
    await tapBackButton(tester);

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

    await tapBackButton(tester);

    expect(find.text('Settings'), findsOneWidget);
  });

  testWidgets(
    'desktop: back from /monitor (opened via More) returns to control',
    (tester) async {
      await pumpDesktopApp(tester);

      // Enter the monitor page the way the bug report describes: the
      // Realtime Output card's "More" action on the control page.
      final more = find.text('More  ›');
      await tester.ensureVisible(more);
      await tester.pumpAndSettle();
      await tester.tap(more);
      await tester.pumpAndSettle();
      expect(find.text('Real-time Monitor'), findsOneWidget);

      await tapBackButton(tester);

      // The scroll offset is preserved per branch, so scroll the control page
      // header back into the build cache before asserting the destination.
      await tester.scrollUntilVisible(
        find.text('XY-SK120'),
        -100,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('XY-SK120'), findsOneWidget);
    },
  );

  testWidgets(
    'desktop: back from /settings (opened via header button) returns to control',
    (tester) async {
      await pumpDesktopApp(tester);

      await tester.tap(
        find.widgetWithIcon(IconButton, Icons.settings_outlined),
      );
      await tester.pumpAndSettle();
      expect(find.text('Settings'), findsOneWidget);

      await tapBackButton(tester);

      expect(find.text('XY-SK120'), findsOneWidget);
    },
  );
}
