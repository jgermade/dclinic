import 'package:material_ui/material_ui.dart';

import '../services/bridge_service.dart';

class ScheduleAppointment {
  ScheduleAppointment({
    required this.id,
    required this.patientName,
    required this.procedure,
    required this.cabinetIndex,
    required this.slotIndex,
    required this.status,
  });

  final String id;
  final String patientName;
  final String procedure;
  int cabinetIndex;
  int slotIndex;
  String status;
}

/// Prototype 1: Treatment-room (cabinet) and day schedule with drag-and-drop
/// rescheduling and Rust-validated status transitions.
class SchedulePrototype extends StatefulWidget {
  const SchedulePrototype({super.key, required this.bridge});

  final BridgeService bridge;

  @override
  State<SchedulePrototype> createState() => _SchedulePrototypeState();
}

class _SchedulePrototypeState extends State<SchedulePrototype> {
  static const _cabinets = [
    'Cabinet 1 (General)',
    'Cabinet 2 (Hygiene)',
    'Cabinet 3 (Surgery)',
  ];

  static const _timeSlots = [
    '09:00',
    '09:30',
    '10:00',
    '10:30',
    '11:00',
    '11:30',
    '12:00',
    '12:30',
  ];

  static const _allStatuses = [
    'scheduled',
    'confirmed',
    'in_progress',
    'completed',
    'billed',
    'cancelled',
    'no_show',
  ];

  final List<ScheduleAppointment> _appointments = [
    ScheduleAppointment(
      id: 'apt-1',
      patientName: 'Lucia Fernandez',
      procedure: 'Check-up & cleaning',
      cabinetIndex: 0,
      slotIndex: 0,
      status: 'confirmed',
    ),
    ScheduleAppointment(
      id: 'apt-2',
      patientName: 'Javier Morales',
      procedure: 'Root canal #16',
      cabinetIndex: 0,
      slotIndex: 2,
      status: 'scheduled',
    ),
    ScheduleAppointment(
      id: 'apt-3',
      patientName: 'Ana Beltran',
      procedure: 'Scaling & polishing',
      cabinetIndex: 1,
      slotIndex: 1,
      status: 'in_progress',
    ),
    ScheduleAppointment(
      id: 'apt-4',
      patientName: 'David Serrano',
      procedure: 'Implant placement #36',
      cabinetIndex: 2,
      slotIndex: 3,
      status: 'confirmed',
    ),
  ];

  String _lastEvent = 'Drag an appointment to another cabinet or time slot.';

  ScheduleAppointment? _appointmentAt(int cabinet, int slot) {
    for (final appointment in _appointments) {
      if (appointment.cabinetIndex == cabinet &&
          appointment.slotIndex == slot) {
        return appointment;
      }
    }
    return null;
  }

  void _moveAppointment(
    ScheduleAppointment appointment,
    int targetCabinet,
    int targetSlot,
  ) {
    final existing = _appointmentAt(targetCabinet, targetSlot);
    if (existing != null && existing.id != appointment.id) {
      setState(() {
        _lastEvent =
            'Slot ${_timeSlots[targetSlot]} in ${_cabinets[targetCabinet]} is already occupied.';
      });
      return;
    }
    setState(() {
      appointment.cabinetIndex = targetCabinet;
      appointment.slotIndex = targetSlot;
      _lastEvent =
          'Moved ${appointment.patientName} to ${_cabinets[targetCabinet]} at ${_timeSlots[targetSlot]}.';
    });
  }

  void _tryTransitionStatus(ScheduleAppointment appointment, String next) {
    final allowed = widget.bridge.canTransitionAppointmentStatus(
      appointment.status,
      next,
    );
    setState(() {
      if (allowed) {
        final prev = appointment.status;
        appointment.status = next;
        _lastEvent =
            'Rust domain rule accepted: ${appointment.patientName} ($prev -> $next).';
      } else {
        _lastEvent =
            'Rust domain rule rejected: cannot transition ${appointment.status} -> $next.';
      }
    });
  }

  Color _statusColor(String status, ColorScheme colors) {
    return switch (status) {
      'scheduled' => colors.secondaryContainer,
      'confirmed' => colors.primaryContainer,
      'in_progress' => Colors.amber.shade100,
      'completed' => Colors.green.shade100,
      'billed' => Colors.teal.shade100,
      'cancelled' || 'no_show' => colors.errorContainer,
      _ => colors.surfaceContainerHighest,
    };
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            liveRegion: true,
            child: Card(
              color: colors.surfaceContainerLow,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    const Icon(Icons.event_note, size: 18),
                    const SizedBox(width: 8),
                    Expanded(child: Text(_lastEvent)),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: 820,
                child: Column(
                  children: [
                    Row(
                      children: [
                        const SizedBox(
                          width: 72,
                          child: Text(
                            'Time',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        for (final cabinet in _cabinets)
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              child: Text(
                                cabinet,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const Divider(),
                    Expanded(
                      child: ListView.builder(
                        itemCount: _timeSlots.length,
                        itemBuilder: (context, slotIndex) {
                          return SizedBox(
                            height: 96,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                SizedBox(
                                  width: 72,
                                  child: Align(
                                    alignment: Alignment.centerLeft,
                                    child: Text(_timeSlots[slotIndex]),
                                  ),
                                ),
                                for (
                                  var cabinetIndex = 0;
                                  cabinetIndex < _cabinets.length;
                                  cabinetIndex++
                                )
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.all(3),
                                      child: _buildSlotCell(
                                        cabinetIndex,
                                        slotIndex,
                                        colors,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSlotCell(int cabinetIndex, int slotIndex, ColorScheme colors) {
    final appointment = _appointmentAt(cabinetIndex, slotIndex);

    return DragTarget<ScheduleAppointment>(
      onWillAcceptWithDetails: (details) =>
          appointment == null || appointment.id == details.data.id,
      onAcceptWithDetails: (details) =>
          _moveAppointment(details.data, cabinetIndex, slotIndex),
      builder: (context, candidateData, rejectedData) {
        final isHighlighted = candidateData.isNotEmpty;
        return Semantics(
          label:
              '${_cabinets[cabinetIndex]} at ${_timeSlots[slotIndex]}, '
              '${appointment == null ? "empty" : "${appointment.patientName}, ${appointment.procedure}, status ${appointment.status}"}',
          child: Container(
            decoration: BoxDecoration(
              color: isHighlighted
                  ? colors.primary.withValues(alpha: 0.15)
                  : colors.surfaceContainerLowest,
              border: Border.all(
                color: isHighlighted ? colors.primary : colors.outlineVariant,
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: appointment == null
                ? const SizedBox.shrink()
                : Draggable<ScheduleAppointment>(
                    data: appointment,
                    feedback: Material(
                      elevation: 6,
                      borderRadius: BorderRadius.circular(8),
                      child: SizedBox(
                        width: 230,
                        height: 88,
                        child: _buildAppointmentCard(
                          appointment,
                          colors,
                          interactive: false,
                        ),
                      ),
                    ),
                    childWhenDragging: Opacity(
                      opacity: 0.35,
                      child: _buildAppointmentCard(
                        appointment,
                        colors,
                        interactive: false,
                      ),
                    ),
                    child: _buildAppointmentCard(
                      appointment,
                      colors,
                      interactive: true,
                    ),
                  ),
          ),
        );
      },
    );
  }

  Widget _buildAppointmentCard(
    ScheduleAppointment appointment,
    ColorScheme colors, {
    required bool interactive,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: _statusColor(appointment.status, colors),
        borderRadius: BorderRadius.circular(7),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  appointment.patientName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                Text(
                  appointment.procedure,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12),
                ),
                Text(
                  'Status: ${appointment.status}',
                  style: const TextStyle(fontSize: 11),
                ),
              ],
            ),
          ),
          if (interactive)
            PopupMenuButton<String>(
              tooltip: 'Change appointment status (validated in Rust)',
              icon: const Icon(Icons.more_vert, size: 18),
              onSelected: (next) => _tryTransitionStatus(appointment, next),
              itemBuilder: (context) => [
                for (final status in _allStatuses)
                  PopupMenuItem<String>(
                    value: status,
                    child: Text('Set: $status'),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
