import 'package:material_ui/material_ui.dart';

import '../services/bridge_service.dart';

/// Prototype 5: RFID card + PIN login and fast user switching on a shared
/// clinic workstation, verified through the Rust bridge.
class RfidLoginPrototype extends StatefulWidget {
  const RfidLoginPrototype({
    super.key,
    required this.bridge,
    required this.activeUser,
    required this.onUserChanged,
  });

  final BridgeService bridge;
  final String? activeUser;
  final ValueChanged<String?> onUserChanged;

  @override
  State<RfidLoginPrototype> createState() => _RfidLoginPrototypeState();
}

class _RfidLoginPrototypeState extends State<RfidLoginPrototype> {
  static const _demoCards = [
    ('DESFIRE-001', 'Dr. Elena Vidal (PIN: 1234)'),
    ('DESFIRE-002', 'Carlos Ruiz (PIN: 5678)'),
    ('NTAG424-003', 'Marta Soler (PIN: 0000)'),
  ];

  final _pinController = TextEditingController();
  String _selectedCardId = _demoCards.first.$1;
  String _feedback =
      'Tap a simulated cryptographic RFID card, enter its 4-digit PIN, and switch user.';
  final List<String> _auditLog = [];

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  void _verifyAndSwitch() {
    final pin = _pinController.text.trim();
    final staff = widget.bridge.verifyDemoCardPin(_selectedCardId, pin);
    final now = DateTime.now();
    final ts =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}';

    setState(() {
      if (staff != null) {
        widget.onUserChanged(staff);
        _pinController.clear();
        _feedback = 'Authenticated via Rust bridge: $staff';
        _auditLog.insert(0, '[$ts] LOGIN OK — $_selectedCardId -> $staff');
      } else {
        _feedback = 'Invalid PIN for card $_selectedCardId (denied by Rust).';
        _auditLog.insert(0, '[$ts] LOGIN FAILED — $_selectedCardId');
      }
    });
  }

  void _lockWorkstation() {
    final now = DateTime.now();
    final ts =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}';
    final previous = widget.activeUser ?? 'none';
    widget.onUserChanged(null);
    setState(() {
      _pinController.clear();
      _feedback = 'Workstation locked. Tap card + PIN to resume.';
      _auditLog.insert(0, '[$ts] LOCKED — previous user: $previous');
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                liveRegion: true,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Active session: ${widget.activeUser ?? "LOCKED"}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(_feedback),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                '1. Tap RFID / NFC card (simulated DESFire / NTAG 424 DNA):',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final card in _demoCards)
                    ChoiceChip(
                      label: Text('${card.$1} — ${card.$2}'),
                      selected: _selectedCardId == card.$1,
                      onSelected: (_) =>
                          setState(() => _selectedCardId = card.$1),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _pinController,
                obscureText: true,
                maxLength: 4,
                keyboardType: TextInputType.number,
                onSubmitted: (_) => _verifyAndSwitch(),
                decoration: const InputDecoration(
                  labelText: '2. Enter 4-digit PIN',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 12,
                runSpacing: 8,
                children: [
                  FilledButton.icon(
                    onPressed: _verifyAndSwitch,
                    icon: const Icon(Icons.badge),
                    label: const Text('Verify card + PIN'),
                  ),
                  OutlinedButton.icon(
                    onPressed: _lockWorkstation,
                    icon: const Icon(Icons.lock),
                    label: const Text('Lock workstation'),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Text(
                'Session Audit Trail (prototype in-memory):',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: _auditLog.isEmpty
                      ? const Text('No authentication events yet.')
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (final entry in _auditLog.take(8))
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 2,
                                ),
                                child: Text(entry),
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
