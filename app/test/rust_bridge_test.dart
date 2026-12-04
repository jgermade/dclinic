import 'dart:io';

import 'package:dclinic_app/src/rust/api.dart';
import 'package:dclinic_app/src/rust/frb_generated.dart';
import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart';
import 'package:flutter_test/flutter_test.dart';

String _nativeLibraryPath() {
  if (Platform.isMacOS) {
    return '../target/debug/libbindings_flutter.dylib';
  }
  if (Platform.isWindows) {
    return '../target/debug/bindings_flutter.dll';
  }
  return '../target/debug/libbindings_flutter.so';
}

void main() {
  setUpAll(() async {
    final libPath = _nativeLibraryPath();
    expect(
      File(libPath).existsSync(),
      isTrue,
      reason:
          'Build bindings-flutter first with `cargo build -p bindings-flutter`',
    );
    await RustLib.init(externalLibrary: ExternalLibrary.open(libPath));
  });

  tearDownAll(() {
    RustLib.dispose();
  });

  test('calls Rust client-core and api-types through flutter_rust_bridge', () {
    expect(clientCoreVersion(), '0.1.0');
    expect(
      ping(message: 'bridge-test'),
      'pong: bridge-test (client-core 0.1.0)',
    );
    expect(
      canTransitionAppointmentStatus(from: 'scheduled', to: 'confirmed'),
      isTrue,
    );
    expect(
      canTransitionAppointmentStatus(from: 'scheduled', to: 'billed'),
      isFalse,
    );
    expect(
      verifyDemoCardPin(cardId: 'DESFIRE-001', pin: '1234'),
      'Dr. Elena Vidal (Dentist)',
    );
    expect(verifyDemoCardPin(cardId: 'DESFIRE-001', pin: '9999'), isNull);
  });
}
