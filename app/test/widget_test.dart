import 'package:dclinic_app/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('DclinicApp renders title and bridge status', (tester) async {
    await tester.pumpWidget(
      const DclinicApp(bridgeStatus: 'pong: test (client-core 0.1.0)'),
    );

    expect(find.text('dclinic'), findsOneWidget);
    expect(find.text('pong: test (client-core 0.1.0)'), findsOneWidget);
  });
}
