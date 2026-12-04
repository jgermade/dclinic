import 'package:dclinic_app/main.dart';
import 'package:dclinic_app/services/bridge_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _FakeBridgeService implements BridgeService {
  @override
  String ping(String message) => 'pong: $message (client-core 0.1.0)';

  @override
  String clientCoreVersion() => '0.1.0';

  @override
  bool canTransitionAppointmentStatus(String from, String to) =>
      from == 'scheduled' && to == 'confirmed';

  @override
  String? verifyDemoCardPin(String cardId, String pin) =>
      cardId == 'DESFIRE-001' && pin == '1234'
      ? 'Dr. Elena Vidal (Dentist)'
      : null;
}

void main() {
  testWidgets('ValidationLabShell navigates through all prototypes', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(DclinicApp(bridge: _FakeBridgeService()));

    // Prototype 1: Schedule
    expect(find.text('dclinic — Schedule'), findsOneWidget);
    expect(find.text('Lucia Fernandez'), findsOneWidget);

    // Prototype 2: Clinical Form
    await tester.tap(find.text('Clinical Form'));
    await tester.pumpAndSettle();
    expect(find.text('dclinic — Clinical Form'), findsOneWidget);
    await tester.enterText(
      find.byType(TextFormField).first,
      'José Niño García',
    );
    await tester.ensureVisible(find.text('Save clinical intake'));
    await tester.tap(find.text('Save clinical intake'));
    await tester.pumpAndSettle();
    expect(find.textContaining('José Niño García'), findsWidgets);

    // Prototype 3: Odontogram
    await tester.tap(find.text('Odontogram'));
    await tester.pumpAndSettle();
    expect(find.text('dclinic — Odontogram'), findsOneWidget);
    await tester.tap(find.text('#11'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Selected tooth #11'), findsOneWidget);

    // Prototype 4: Radiograph
    await tester.tap(find.text('Radiograph'));
    await tester.pumpAndSettle();
    expect(find.text('dclinic — Radiograph'), findsOneWidget);
    expect(find.text('Load ~11 MB radiograph'), findsOneWidget);

    // Prototype 5: RFID + PIN
    await tester.tap(find.text('RFID + PIN'));
    await tester.pumpAndSettle();
    expect(find.text('dclinic — RFID + PIN'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '1234');
    await tester.tap(find.text('Verify card + PIN'));
    await tester.pumpAndSettle();
    expect(find.text('Dr. Elena Vidal (Dentist)'), findsOneWidget);

    // Prototypes 6 & 7: Bridge & A11y
    await tester.tap(find.text('Bridge & A11y'));
    await tester.pumpAndSettle();
    expect(find.text('dclinic — Bridge & A11y'), findsOneWidget);
    expect(
      find.textContaining('pong: validation-lab (client-core 0.1.0)'),
      findsOneWidget,
    );
  });
}
