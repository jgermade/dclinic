import 'package:material_ui/material_ui.dart';

enum ToothFinding {
  healthy('Healthy', Colors.white),
  caries('Caries', Color(0xFFE53935)),
  filling('Filling', Color(0xFF1E88E5)),
  crown('Crown', Color(0xFFFDD835)),
  missing('Missing', Color(0xFF9E9E9E));

  const ToothFinding(this.label, this.color);

  final String label;
  final Color color;
}

/// Prototype 3: Interactive FDI adult odontogram rendered with `CustomPainter`
/// and individual tooth hit-testing + selection.
class OdontogramPrototype extends StatefulWidget {
  const OdontogramPrototype({super.key});

  @override
  State<OdontogramPrototype> createState() => _OdontogramPrototypeState();
}

class _OdontogramPrototypeState extends State<OdontogramPrototype> {
  static const List<int> _upperArch = [
    18,
    17,
    16,
    15,
    14,
    13,
    12,
    11,
    21,
    22,
    23,
    24,
    25,
    26,
    27,
    28,
  ];

  static const List<int> _lowerArch = [
    48,
    47,
    46,
    45,
    44,
    43,
    42,
    41,
    31,
    32,
    33,
    34,
    35,
    36,
    37,
    38,
  ];

  final Map<int, ToothFinding> _findings = {
    16: ToothFinding.caries,
    26: ToothFinding.filling,
    36: ToothFinding.crown,
    48: ToothFinding.missing,
  };

  int? _selectedTooth = 16;
  ToothFinding _activeTool = ToothFinding.caries;

  void _selectAndApply(int toothNumber) {
    setState(() {
      _selectedTooth = toothNumber;
      _findings[toothNumber] = _activeTool;
    });
  }

  int? _hitTestTooth(Offset localPosition, Size canvasSize) {
    final rects = _computeToothRects(canvasSize);
    for (final entry in rects.entries) {
      if (entry.value.contains(localPosition)) {
        return entry.key;
      }
    }
    return null;
  }

  static Map<int, Rect> _computeToothRects(Size size) {
    const columns = 16;
    const horizontalPadding = 16.0;
    const gap = 6.0;
    final usableWidth = size.width - horizontalPadding * 2;
    final cellWidth = (usableWidth - gap * (columns - 1)) / columns;
    final toothSize = cellWidth.clamp(24.0, 52.0);
    final totalWidth = toothSize * columns + gap * (columns - 1);
    final startX = (size.width - totalWidth) / 2;

    final upperY = size.height * 0.22;
    final lowerY = size.height * 0.58;

    final map = <int, Rect>{};
    for (var i = 0; i < columns; i++) {
      final x = startX + i * (toothSize + gap);
      map[_upperArch[i]] = Rect.fromLTWH(x, upperY, toothSize, toothSize);
      map[_lowerArch[i]] = Rect.fromLTWH(x, lowerY, toothSize, toothSize);
    }
    return map;
  }

  @override
  Widget build(BuildContext context) {
    final selectedFinding = _selectedTooth == null
        ? null
        : (_findings[_selectedTooth] ?? ToothFinding.healthy);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text(
                'Active tool:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              for (final finding in ToothFinding.values)
                ChoiceChip(
                  label: Text(finding.label),
                  selected: _activeTool == finding,
                  avatar: CircleAvatar(
                    backgroundColor: finding.color,
                    radius: 7,
                  ),
                  onSelected: (_) => setState(() => _activeTool = finding),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Semantics(
            liveRegion: true,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  _selectedTooth == null
                      ? 'Tap a tooth in the odontogram to mark it.'
                      : 'Selected tooth #$_selectedTooth — ${selectedFinding!.label}.',
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final canvasSize = Size(
                  constraints.maxWidth.clamp(680.0, 1200.0),
                  constraints.maxHeight.clamp(260.0, 420.0),
                );
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: GestureDetector(
                    onTapUp: (details) {
                      final hit = _hitTestTooth(
                        details.localPosition,
                        canvasSize,
                      );
                      if (hit != null) {
                        _selectAndApply(hit);
                      }
                    },
                    child: Semantics(
                      label:
                          'Interactive adult FDI odontogram canvas with 32 teeth',
                      child: CustomPaint(
                        size: canvasSize,
                        painter: _OdontogramPainter(
                          toothRects: _computeToothRects(canvasSize),
                          findings: _findings,
                          selectedTooth: _selectedTooth,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Keyboard-accessible quick tooth selector (FDI):',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (final tooth in [..._upperArch, ..._lowerArch])
                  Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: ActionChip(
                      label: Text('#$tooth'),
                      onPressed: () => _selectAndApply(tooth),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OdontogramPainter extends CustomPainter {
  _OdontogramPainter({
    required this.toothRects,
    required this.findings,
    required this.selectedTooth,
  });

  final Map<int, Rect> toothRects;
  final Map<int, ToothFinding> findings;
  final int? selectedTooth;

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()..color = const Color(0xFFF8FAFC);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(12)),
      bgPaint,
    );

    final midlinePaint = Paint()
      ..color = Colors.blueGrey.withValues(alpha: 0.35)
      ..strokeWidth = 1.5;
    canvas.drawLine(
      Offset(size.width / 2, 16),
      Offset(size.width / 2, size.height - 16),
      midlinePaint,
    );
    canvas.drawLine(
      Offset(16, size.height / 2),
      Offset(size.width - 16, size.height / 2),
      midlinePaint,
    );

    for (final entry in toothRects.entries) {
      final toothNumber = entry.key;
      final rect = entry.value;
      final finding = findings[toothNumber] ?? ToothFinding.healthy;
      final isSelected = toothNumber == selectedTooth;

      final fillPaint = Paint()..color = finding.color;
      final strokePaint = Paint()
        ..color = isSelected ? const Color(0xFF00695C) : Colors.blueGrey
        ..style = PaintingStyle.stroke
        ..strokeWidth = isSelected ? 3.0 : 1.2;

      final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(6));
      canvas.drawRRect(rrect, fillPaint);
      canvas.drawRRect(rrect, strokePaint);

      // Draw inner occlusal square to resemble a 5-surface dental chart cell.
      final inset = rect.deflate(rect.width * 0.26);
      canvas.drawRect(inset, strokePaint..strokeWidth = 1.0);
      canvas.drawLine(rect.topLeft, inset.topLeft, strokePaint);
      canvas.drawLine(rect.topRight, inset.topRight, strokePaint);
      canvas.drawLine(rect.bottomLeft, inset.bottomLeft, strokePaint);
      canvas.drawLine(rect.bottomRight, inset.bottomRight, strokePaint);

      if (finding == ToothFinding.missing) {
        final crossPaint = Paint()
          ..color = Colors.black54
          ..strokeWidth = 2.0;
        canvas.drawLine(rect.topLeft, rect.bottomRight, crossPaint);
        canvas.drawLine(rect.topRight, rect.bottomLeft, crossPaint);
      }

      final textPainter = TextPainter(
        text: TextSpan(
          text: '$toothNumber',
          style: TextStyle(
            color: Colors.black87,
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      final isUpper = toothNumber < 30;
      final labelOffset = Offset(
        rect.center.dx - textPainter.width / 2,
        isUpper ? rect.top - 16 : rect.bottom + 4,
      );
      textPainter.paint(canvas, labelOffset);
    }
  }

  @override
  bool shouldRepaint(covariant _OdontogramPainter oldDelegate) {
    return oldDelegate.selectedTooth != selectedTooth ||
        oldDelegate.findings != findings ||
        oldDelegate.toothRects != toothRects;
  }
}
