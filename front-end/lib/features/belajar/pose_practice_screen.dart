import 'dart:io';
import 'dart:math' as math;

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

import '../../core/services/culture_service.dart';
import '../../core/theme/app_colors.dart';

class PosePracticeScreen extends StatefulWidget {
  final Map<String, dynamic> dance;
  final Map<String, dynamic>? currentStep;

  const PosePracticeScreen({super.key, required this.dance, this.currentStep});

  @override
  State<PosePracticeScreen> createState() => _PosePracticeScreenState();
}

class _PosePracticeScreenState extends State<PosePracticeScreen> {
  CameraController? _cameraController;
  PoseDetector? _poseDetector;
  bool _isProcessing = false;
  bool _cameraReady = false;

  List<PoseLandmark> _landmarks = [];
  Size _imageSize = Size.zero;
  int _accuracyScore = 0;
  String _feedbackText = 'Posisikan tubuh di depan kamera';
  bool _stepCompleted = false;

  @override
  void initState() {
    super.initState();
    _initPoseAndCamera();
  }

  Future<void> _initPoseAndCamera() async {
    try {
      _poseDetector = PoseDetector(
        options: PoseDetectorOptions(mode: PoseDetectionMode.stream),
      );

      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        if (mounted) {
          setState(
            () => _feedbackText = 'Kamera tidak ditemukan di perangkat ini',
          );
        }
        return;
      }

      final frontCamera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );

      _cameraController = CameraController(
        frontCamera,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: Platform.isAndroid
            ? ImageFormatGroup.nv21
            : ImageFormatGroup.bgra8888,
      );

      await _cameraController!.initialize();
      if (!mounted) return;

      setState(() => _cameraReady = true);
      _cameraController!.startImageStream(_processCameraImage);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _cameraReady = false;
        _feedbackText = 'Kamera gagal dibuka. Pastikan izin kamera diaktifkan.';
      });
    }
  }

  Future<void> _processCameraImage(CameraImage image) async {
    if (_isProcessing || _poseDetector == null || _cameraController == null) {
      return;
    }
    _isProcessing = true;

    try {
      final inputImage = _convertCameraImage(image);
      if (inputImage == null) return;

      final poses = await _poseDetector!.processImage(inputImage);
      if (!mounted) return;

      if (poses.isNotEmpty) {
        final pose = poses.first;
        final score = _evaluateDancePose(pose);

        setState(() {
          _imageSize = Size(image.width.toDouble(), image.height.toDouble());
          _landmarks = pose.landmarks.values.toList();
          _accuracyScore = score;
          _feedbackText = score >= 75
              ? 'Gerakan Tepat! Pertahankan posisi'
              : 'Angkat kedua siku sejajar bahu';
        });

        // Otomatis simpan progres jika akurasi >= 80% dan ada step aktif
        if (score >= 80 && !_stepCompleted && widget.currentStep != null) {
          final stepId = widget.currentStep!['id'] as int;
          _stepCompleted = true; // cegah request ganda selagi menunggu
          try {
            await CultureService().completeDanceStep(stepId);

            final ids = List<dynamic>.from(
              widget.dance['completed_step_ids'] as List? ?? [],
            );
            if (!ids.contains(stepId)) ids.add(stepId);
            widget.dance['completed_step_ids'] = ids;

            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Target pose tercapai! Progres otomatis disimpan.',
                  ),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            }
          } catch (e) {
            _stepCompleted = false; // boleh dicoba lagi di frame berikutnya
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(e.toString().replaceFirst('Exception: ', '')),
                  backgroundColor: AppColors.error,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            }
          }
        }
      } else {
        setState(() {
          _landmarks = [];
          _accuracyScore = 0;
          _feedbackText = 'Tubuh belum terdeteksi di frame';
        });
      }
    } finally {
      _isProcessing = false;
    }
  }

  /// Menghitung akurasi sudut siku & bahu (contoh pose dasar tari tradisional)
  int _evaluateDancePose(Pose pose) {
    final leftShoulder = pose.landmarks[PoseLandmarkType.leftShoulder];
    final leftElbow = pose.landmarks[PoseLandmarkType.leftElbow];
    final leftWrist = pose.landmarks[PoseLandmarkType.leftWrist];

    final rightShoulder = pose.landmarks[PoseLandmarkType.rightShoulder];
    final rightElbow = pose.landmarks[PoseLandmarkType.rightElbow];
    final rightWrist = pose.landmarks[PoseLandmarkType.rightWrist];

    if (leftShoulder == null ||
        leftElbow == null ||
        leftWrist == null ||
        rightShoulder == null ||
        rightElbow == null ||
        rightWrist == null) {
      return 30;
    }

    final leftAngle = _calculateAngle(leftShoulder, leftElbow, leftWrist);
    final rightAngle = _calculateAngle(rightShoulder, rightElbow, rightWrist);

    // Target sudut siku terbuka ~90-120 derajat
    const targetAngle = 105.0;
    final leftDiff = (leftAngle - targetAngle).abs();
    final rightDiff = (rightAngle - targetAngle).abs();
    final avgDiff = (leftDiff + rightDiff) / 2;

    final rawScore = (100 - (avgDiff * 1.4)).clamp(0, 100).toInt();
    return rawScore;
  }

  double _calculateAngle(
    PoseLandmark first,
    PoseLandmark mid,
    PoseLandmark last,
  ) {
    final radians =
        math.atan2(last.y - mid.y, last.x - mid.x) -
        math.atan2(first.y - mid.y, first.x - mid.x);
    var degrees = (radians * 180.0 / math.pi).abs();
    if (degrees > 180.0) degrees = 360.0 - degrees;
    return degrees;
  }

  InputImage? _convertCameraImage(CameraImage image) {
    final camera = _cameraController!.description;
    final rotation = InputImageRotationValue.fromRawValue(
      camera.sensorOrientation,
    );
    if (rotation == null) return null;

    final format = InputImageFormatValue.fromRawValue(image.format.raw);
    if (format == null) return null;

    final WriteBuffer allBytes = WriteBuffer();
    for (final Plane plane in image.planes) {
      allBytes.putUint8List(plane.bytes);
    }
    final bytes = allBytes.done().buffer.asUint8List();

    return InputImage.fromBytes(
      bytes: bytes,
      metadata: InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: rotation,
        format: format,
        bytesPerRow: image.planes.first.bytesPerRow,
      ),
    );
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _poseDetector?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final stepTitle =
        widget.currentStep?['title'] ?? widget.dance['title'] ?? 'Latihan Pose';

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(
          stepTitle.toString(),
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      body: !_cameraReady || _cameraController == null
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            )
          : Stack(
              fit: StackFit.expand,
              children: [
                CameraPreview(_cameraController!),
                if (_landmarks.isNotEmpty && _imageSize != Size.zero)
                  CustomPaint(
                    painter: _PosePainter(
                      landmarks: _landmarks,
                      imageSize: _imageSize,
                    ),
                  ),

                // Panel Skor & Umpan Balik di Bagian Bawah
                Positioned(
                  left: 20,
                  right: 20,
                  bottom: 28,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.78),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: _accuracyScore >= 75
                            ? Colors.greenAccent
                            : Colors.white24,
                      ),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 26,
                          backgroundColor: _accuracyScore >= 75
                              ? Colors.green
                              : AppColors.primary,
                          child: Text(
                            '$_accuracyScore%',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _feedbackText,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14.5,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _stepCompleted
                                    ? 'Langkah selesai tersimpan ke profil'
                                    : 'Capai skor 80% untuk menyelesaikan tahap ini',
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _PosePainter extends CustomPainter {
  final List<PoseLandmark> landmarks;
  final Size imageSize;

  _PosePainter({required this.landmarks, required this.imageSize});

  @override
  void paint(Canvas canvas, Size size) {
    final pointPaint = Paint()
      ..color = Colors.amberAccent
      ..strokeWidth = 6
      ..style = PaintingStyle.fill;

    for (final landmark in landmarks) {
      if (landmark.likelihood < 0.5) continue;
      // Mirror X untuk kamera depan
      final dx = size.width - (landmark.y / imageSize.width) * size.width;
      final dy = (landmark.x / imageSize.height) * size.height;
      canvas.drawCircle(Offset(dx, dy), 5, pointPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _PosePainter oldDelegate) => true;
}
