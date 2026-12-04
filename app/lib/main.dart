import 'package:material_ui/material_ui.dart';

import 'src/rust/api.dart';
import 'src/rust/frb_generated.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await RustLib.init();
  runApp(const DclinicApp());
}

class DclinicApp extends StatelessWidget {
  const DclinicApp({super.key, this.bridgeStatus});

  /// Optional override used by widget tests that do not load the native FFI library.
  final String? bridgeStatus;

  @override
  Widget build(BuildContext context) {
    final statusText = bridgeStatus ?? ping(message: 'hello from Flutter');

    return MaterialApp(
      title: 'dclinic',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      ),
      home: Scaffold(
        appBar: AppBar(title: const Text('dclinic')),
        body: Center(
          child: Text(statusText),
        ),
      ),
    );
  }
}
