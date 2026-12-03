import 'dart:typed_data';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';
import 'location_service.dart';

class WatermarkedCameraScreen extends StatefulWidget {
  const WatermarkedCameraScreen(
      {super.key, required this.location, required this.purpose});
  final LatLng location;
  final String purpose;
  @override
  State<WatermarkedCameraScreen> createState() =>
      _WatermarkedCameraScreenState();
}

class _WatermarkedCameraScreenState extends State<WatermarkedCameraScreen> {
  CameraController? _controller;
  bool _busy = true;
  String? _error;
  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    try {
      final cams = await availableCameras();
      if (cams.isEmpty) throw Exception('No camera is available.');
      _controller = CameraController(cams.first, ResolutionPreset.high,
          enableAudio: false);
      await _controller!.initialize();
    } catch (e) {
      _error = e.toString();
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _capture() async {
    final c = _controller;
    if (c == null || !c.value.isInitialized) return;
    try {
      final shot = await c.takePicture();
      final bytes = await shot.readAsBytes();
      final decoded = img.decodeImage(bytes);
      if (decoded == null) throw Exception('Could not process camera image.');
      final stamp = DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now());
      final liveLocation = await LocationService.current();
      final text =
          '${liveLocation.latitude.toStringAsFixed(6)}, ${liveLocation.longitude.toStringAsFixed(6)}  |  $stamp';
      img.fillRect(decoded,
          x1: 0,
          y1: decoded.height - 52,
          x2: decoded.width,
          y2: decoded.height,
          color: img.ColorRgba8(0, 0, 0, 190));
      img.drawString(decoded, text,
          x: 12,
          y: decoded.height - 37,
          font: img.arial24,
          color: img.ColorRgb8(255, 255, 255));
      final out = Uint8List.fromList(img.encodeJpg(decoded, quality: 88));
      if (mounted) Navigator.pop(context, out);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Capture failed: $e')));
      }
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: Text('${widget.purpose} photo')),
      body: _busy
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Padding(
                      padding: const EdgeInsets.all(24), child: Text(_error!)))
              : Stack(fit: StackFit.expand, children: [
                  CameraPreview(_controller!),
                  Positioned(
                      left: 12,
                      right: 12,
                      bottom: 24,
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Text(
                            'GPS ${widget.location.latitude.toStringAsFixed(5)}, ${widget.location.longitude.toStringAsFixed(5)}',
                            style: const TextStyle(
                                color: Colors.white,
                                backgroundColor: Colors.black54)),
                        const SizedBox(height: 12),
                        FilledButton.icon(
                            onPressed: _capture,
                            icon: const Icon(Icons.camera_alt),
                            label: const Text('Capture live photo'))
                      ]))
                ]));
}
