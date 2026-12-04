import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart';
import 'package:material_ui/material_ui.dart';

import 'prototypes/bridge_a11y_prototype.dart';
import 'prototypes/clinical_form_prototype.dart';
import 'prototypes/odontogram_prototype.dart';
import 'prototypes/radiograph_prototype.dart';
import 'prototypes/rfid_login_prototype.dart';
import 'prototypes/schedule_prototype.dart';
import 'services/bridge_service.dart';
import 'src/rust/frb_generated.dart';

ExternalLibrary? _resolveExternalLibrary() {
  if (Platform.isMacOS) {
    try {
      return ExternalLibrary.open('@rpath/libbindings_flutter.dylib');
    } catch (_) {
      // Fall back to flutter_rust_bridge default loader (e.g. non-packaged runs).
    }
  }
  return null;
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await RustLib.init(externalLibrary: _resolveExternalLibrary());
    runApp(const DclinicApp());
  } catch (error, stackTrace) {
    runApp(
      MaterialApp(
        title: 'dclinic — Startup Error',
        home: Scaffold(
          appBar: AppBar(title: const Text('dclinic — Startup Error')),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: SelectableText(
              'Failed to initialize Rust bridge:\n\n$error\n\n$stackTrace',
            ),
          ),
        ),
      ),
    );
  }
}

class DclinicApp extends StatelessWidget {
  const DclinicApp({super.key, this.bridge = const LiveBridgeService()});

  final BridgeService bridge;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'dclinic — Validation Lab',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      ),
      home: ValidationLabShell(bridge: bridge),
    );
  }
}

class _SelectTabIntent extends Intent {
  const _SelectTabIntent(this.index);

  final int index;
}

class ValidationLabShell extends StatefulWidget {
  const ValidationLabShell({super.key, required this.bridge});

  final BridgeService bridge;

  @override
  State<ValidationLabShell> createState() => _ValidationLabShellState();
}

class _ValidationLabShellState extends State<ValidationLabShell> {
  int _selectedIndex = 0;
  String? _activeUser;

  static const _destinations = [
    (Icons.calendar_month, 'Schedule'),
    (Icons.assignment, 'Clinical Form'),
    (Icons.grid_view, 'Odontogram'),
    (Icons.medical_information, 'Radiograph'),
    (Icons.badge, 'RFID + PIN'),
    (Icons.hub, 'Bridge & A11y'),
  ];

  void _selectTab(int index) {
    if (index >= 0 && index < _destinations.length) {
      setState(() => _selectedIndex = index);
    }
  }

  Widget _buildActivePrototype() {
    return switch (_selectedIndex) {
      0 => SchedulePrototype(bridge: widget.bridge),
      1 => const ClinicalFormPrototype(),
      2 => const OdontogramPrototype(),
      3 => const RadiographPrototype(),
      4 => RfidLoginPrototype(
        bridge: widget.bridge,
        activeUser: _activeUser,
        onUserChanged: (user) => setState(() => _activeUser = user),
      ),
      _ => BridgeA11yPrototype(bridge: widget.bridge),
    };
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 760;

    return Shortcuts(
      shortcuts: {
        const SingleActivator(LogicalKeyboardKey.digit1, control: true):
            const _SelectTabIntent(0),
        const SingleActivator(LogicalKeyboardKey.digit2, control: true):
            const _SelectTabIntent(1),
        const SingleActivator(LogicalKeyboardKey.digit3, control: true):
            const _SelectTabIntent(2),
        const SingleActivator(LogicalKeyboardKey.digit4, control: true):
            const _SelectTabIntent(3),
        const SingleActivator(LogicalKeyboardKey.digit5, control: true):
            const _SelectTabIntent(4),
        const SingleActivator(LogicalKeyboardKey.digit6, control: true):
            const _SelectTabIntent(5),
      },
      child: Actions(
        actions: {
          _SelectTabIntent: CallbackAction<_SelectTabIntent>(
            onInvoke: (intent) {
              _selectTab(intent.index);
              return null;
            },
          ),
        },
        child: Scaffold(
          appBar: AppBar(
            title: Text('dclinic — ${_destinations[_selectedIndex].$2}'),
            actions: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Center(
                  child: Chip(
                    avatar: Icon(
                      _activeUser == null ? Icons.lock : Icons.person,
                      size: 16,
                    ),
                    label: Text(_activeUser ?? 'Locked'),
                  ),
                ),
              ),
            ],
          ),
          body: Row(
            children: [
              if (isWide)
                NavigationRail(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: _selectTab,
                  labelType: NavigationRailLabelType.all,
                  destinations: [
                    for (final dest in _destinations)
                      NavigationRailDestination(
                        icon: Icon(dest.$1),
                        label: Text(dest.$2),
                      ),
                  ],
                ),
              if (isWide) const VerticalDivider(width: 1),
              Expanded(child: _buildActivePrototype()),
            ],
          ),
          bottomNavigationBar: isWide
              ? null
              : NavigationBar(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: _selectTab,
                  destinations: [
                    for (final dest in _destinations)
                      NavigationDestination(
                        icon: Icon(dest.$1),
                        label: dest.$2,
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}
