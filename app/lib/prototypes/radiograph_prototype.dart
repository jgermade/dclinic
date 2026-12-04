import 'dart:async';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

class _SyntheticRadiographPayload {
  const _SyntheticRadiographPayload({
    required this.fullWidth,
    required this.fullHeight,
    required this.fullRgba,
    required this.thumbWidth,
    required this.thumbHeight,
    required this.thumbRgba,
  });

  final int fullWidth;
  final int fullHeight;
  final Uint8List fullRgba;
  final int thumbWidth;
  final int thumbHeight;
  final Uint8List thumbRgba;
}

/// Runs inside a background Dart isolate to synthesize a ~11.5 MB RGBA
/// panoramic dental radiograph and a downscaled thumbnail off the UI thread.
_SyntheticRadiographPayload _generateRadiographOffThread(int scale) {
  final fullWidth = 1200 * scale;
  final fullHeight = 600 * scale;
  final fullRgba = Uint8List(fullWidth * fullHeight * 4);

  final centerX = fullWidth / 2;
  final centerY = fullHeight / 2;

  for (var y = 0; y < fullHeight; y++) {
    final ny = (y - centerY) / (fullHeight * 0.45);
    for (var x = 0; x < fullWidth; x++) {
      final nx = (x - centerX) / (fullWidth * 0.45);
      // Curved dental arch intensity profile.
      final archY = 0.25 * nx * nx - 0.12;
      final distFromArch = (ny - archY).abs();
      final toothBand = math.exp(-distFromArch * distFromArch * 28.0);
      final toothRibs = 0.5 + 0.5 * math.cos(nx * math.pi * 16.0);
      final jawBone = math.exp(-(nx * nx * 0.6 + ny * ny * 1.4));

      final intensity = ((20 + 135 * jawBone + 85 * toothBand * toothRibs)
              .clamp(0, 255))
          .toInt();

      final offset = (y * fullWidth + x) * 4;
      fullRgba[offset] = intensity;
      fullRgba[offset + 1] = intensity;
      fullRgba[offset + 2] = (intensity * 1.04).clamp(0, 255).toInt();
      fullRgba[offset + 3] = 255;
    }
  }

  const thumbWidth = 300;
  const thumbHeight = 150;
  final thumbRgba = Uint8List(thumbWidth * thumbHeight * 4);
  final strideX = fullWidth ~/ thumbWidth;
  final strideY = fullHeight ~/ thumbHeight;

  for (var ty = 0; ty < thumbHeight; ty++) {
    final sy = ty * strideY;
    for (var tx = 0; tx < thumbWidth; tx++) {
      final sx = tx * strideX;
      final src = (sy * fullWidth + sx) * 4;
      final dst = (ty * thumbWidth + tx) * 4;
      thumbRgba[dst] = fullRgba[src];
      thumbRgba[dst + 1] = fullRgba[src + 1];
      thumbRgba[dst + 2] = fullRgba[src + 2];
      thumbRgba[dst + 3] = 255;
    }
  }

  return _SyntheticRadiographPayload(
    fullWidth: fullWidth,
    fullHeight: fullHeight,
    fullRgba: fullRgba,
    thumbWidth: thumbWidth,
    thumbHeight: thumbHeight,
    thumbRgba: thumbRgba,
  );
}

Future<ui.Image> _decodeRgba(Uint8List bytes, int width, int height) {
  final completer = Completer<ui.Image>();
  ui.decodeImageFromPixels(
    bytes,
    width,
    height,
    ui.PixelFormat.rgba8888,
    completer.complete,
  );
  return completer.future;
}

/// Prototype 4: Multi-megabyte radiograph loading with upfront thumbnail
/// preview and off-UI-thread decoding/downscaling.
class RadiographPrototype extends StatefulWidget {
  const RadiographPrototype({super.key});

  @override
  State<RadiographPrototype> createState() => _RadiographPrototypeState();
}

class _RadiographPrototypeState extends State<RadiographPrototype> {
  ui.Image? _thumbnail;
  ui.Image? _fullImage;
  bool _loading = false;
  String _metrics =
      'Press "Load ~11 MB radiograph" to test off-UI-thread decoding and thumbnail preview.';

  @override
  void dispose() {
    _thumbnail?.dispose();
    _fullImage?.dispose();
    super.dispose();
  }

  Future<void> _loadRadiograph() async {
    setState(() {
      _loading = true;
      _metrics = 'Generating & downscaling radiograph in background isolate...';
    });

    final stopwatch = Stopwatch()..start();
    final payload = await Isolate.run(() => _generateRadiographOffThread(2));
    final isolateMs = stopwatch.elapsedMilliseconds;

    final thumb = await _decodeRgba(
      payload.thumbRgba,
      payload.thumbWidth,
      payload.thumbHeight,
    );
    final thumbMs = stopwatch.elapsedMilliseconds;

    if (!mounted) {
      thumb.dispose();
      return;
    }
    setState(() {
      _thumbnail?.dispose();
      _thumbnail = thumb;
      _metrics =
          'Thumbnail ready in ${thumbMs}ms (isolate: ${isolateMs}ms). Decoding full '
          '${payload.fullWidth}x${payload.fullHeight} '
          '(${(payload.fullRgba.lengthInBytes / (1024 * 1024)).toStringAsFixed(1)} MB)...';
    });

    final full = await _decodeRgba(
      payload.fullRgba,
      payload.fullWidth,
      payload.fullHeight,
    );
    final totalMs = stopwatch.elapsedMilliseconds;

    if (!mounted) {
      full.dispose();
      return;
    }
    setState(() {
      _fullImage?.dispose();
      _fullImage = full;
      _loading = false;
      _metrics =
          'Loaded ${payload.fullWidth}x${payload.fullHeight} radiograph '
          '(${(payload.fullRgba.lengthInBytes / (1024 * 1024)).toStringAsFixed(1)} MB RGBA) — '
          'thumbnail: ${thumbMs}ms, full image: ${totalMs}ms. Pinch or scroll to zoom.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final activeImage = _fullImage ?? _thumbnail;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              FilledButton.icon(
                onPressed: _loading ? null : _loadRadiograph,
                icon: const Icon(Icons.medical_information),
                label: const Text('Load ~11 MB radiograph'),
              ),
              if (_loading) const CircularProgressIndicator(),
            ],
          ),
          const SizedBox(height: 12),
          Semantics(
            liveRegion: true,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(_metrics),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(12),
              ),
              child: activeImage == null
                  ? const Center(
                      child: Text(
                        'No radiograph loaded',
                        style: TextStyle(color: Colors.white70),
                      ),
                    )
                  : InteractiveViewer(
                      minScale: 0.5,
                      maxScale: 5.0,
                      child: Center(
                        child: RawImage(
                          image: activeImage,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
