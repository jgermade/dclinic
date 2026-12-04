import 'package:material_ui/material_ui.dart';

import '../services/bridge_service.dart';

/// Prototypes 6 & 7: Interactive Rust FFI bridge verification panel and
/// accessibility / keyboard navigation checklist.
class BridgeA11yPrototype extends StatefulWidget {
  const BridgeA11yPrototype({super.key, required this.bridge});

  final BridgeService bridge;

  @override
  State<BridgeA11yPrototype> createState() => _BridgeA11yPrototypeState();
}

class _BridgeA11yPrototypeState extends State<BridgeA11yPrototype> {
  final _messageController = TextEditingController(text: 'validation-lab');
  String _pingResult = '';
  int _elapsedMicros = 0;

  @override
  void initState() {
    super.initState();
    _runPing();
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  void _runPing() {
    final sw = Stopwatch()..start();
    final reply = widget.bridge.ping(_messageController.text.trim());
    sw.stop();
    setState(() {
      _pingResult = reply;
      _elapsedMicros = sw.elapsedMicroseconds;
    });
  }

  @override
  Widget build(BuildContext context) {
    final coreVersion = widget.bridge.clientCoreVersion();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Prototype 6 — Rust FFI Bridge (client-core)',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text('client-core version: $coreVersion'),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _messageController,
                              decoration: const InputDecoration(
                                labelText: 'Message to Rust client-core',
                                border: OutlineInputBorder(),
                              ),
                              onSubmitted: (_) => _runPing(),
                            ),
                          ),
                          const SizedBox(width: 12),
                          FilledButton(
                            onPressed: _runPing,
                            child: const Text('Call Rust'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          'Reply: $_pingResult ($_elapsedMicros µs)',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Prototype 7 — Accessibility & Keyboard Audit',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        '• Use Tab / Shift+Tab to traverse controls in every prototype.',
                      ),
                      Text(
                        '• Press Ctrl+1 through Ctrl+6 to switch prototype tabs.',
                      ),
                      Text(
                        '• Live-region status cards announce schedule moves, form saves, '
                        'odontogram selections, radiograph timings, and RFID login events.',
                      ),
                      Text(
                        '• Verify with Windows Narrator / NVDA and Android TalkBack.',
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
