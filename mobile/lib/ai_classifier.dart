import 'robot_mission.dart';
import 'dart:convert';
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class AIClassifierPage extends StatefulWidget {
  final void Function(String wasteName, String category) onRobotDeploy;

  const AIClassifierPage({
    super.key,
    required this.onRobotDeploy,
  });

  @override
  State<AIClassifierPage> createState() => _AIClassifierPageState();
}

class _AIClassifierPageState extends State<AIClassifierPage>
    with SingleTickerProviderStateMixin {
  final ImagePicker _picker = ImagePicker();

  // ============================================================
  // FASTAPI BACKEND
  // ============================================================

static const String apiUrl =
    'https://medical-waste-ai-robotics.onrender.com/predict';
  // ============================================================
  // CAMERA
  // ============================================================

  CameraController? _cameraController;

  bool _cameraReady = false;
  bool _cameraStarting = false;

  String? _cameraError;

  // ============================================================
  // IMAGE
  // ============================================================

  XFile? _capturedImage;
  Uint8List? _imageBytes;

  // ============================================================
  // AI STATE
  // ============================================================

  bool _isAnalyzing = false;
  bool _hasResult = false;

  String _wasteName = '';
  String _wasteType = '';
  String _category = '';
  String _hazard = '';
  String _confidence = '';
  String _bin = '';
  String _compartment = '';
  String _action = '';

  String? _errorMessage;

  // ============================================================
  // ANIMATION
  // ============================================================

  late final AnimationController _scanController;

  @override
  void initState() {
    super.initState();

    _scanController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _scanController.dispose();
    _cameraController?.dispose();
    super.dispose();
  }

  // ============================================================
  // START CAMERA
  // ============================================================

  Future<void> _startCamera() async {
    if (_cameraReady || _cameraStarting) {
      return;
    }

    setState(() {
      _cameraStarting = true;
      _cameraError = null;
      _errorMessage = null;
    });

    try {
      final cameras = await availableCameras();

      if (cameras.isEmpty) {
        throw Exception('No camera detected.');
      }

      CameraDescription selectedCamera = cameras.first;

      for (final camera in cameras) {
        if (camera.lensDirection ==
            CameraLensDirection.back) {
          selectedCamera = camera;
          break;
        }
      }

      final controller = CameraController(
        selectedCamera,
        ResolutionPreset.high,
        enableAudio: false,
      );

      await controller.initialize();

      if (!mounted) {
        await controller.dispose();
        return;
      }

      setState(() {
        _cameraController = controller;
        _cameraReady = true;
        _cameraStarting = false;
      });
    } catch (e) {
      if (!mounted) {
        return;
      }

      setState(() {
        _cameraStarting = false;
        _cameraReady = false;

        _cameraError =
            'Camera could not start.\n\n'
            'Please allow camera permission in Chrome '
            'and try again.';
      });
    }
  }

  // ============================================================
  // STOP CAMERA
  // ============================================================

  Future<void> _stopCamera() async {
    final controller = _cameraController;

    _cameraController = null;

    if (mounted) {
      setState(() {
        _cameraReady = false;
      });
    }

    await controller?.dispose();
  }

  // ============================================================
  // CAPTURE CAMERA IMAGE
  // ============================================================

  Future<void> _captureAndAnalyze() async {
    final controller = _cameraController;

    if (controller == null ||
        !controller.value.isInitialized ||
        controller.value.isTakingPicture ||
        _isAnalyzing) {
      return;
    }

    try {
      final image = await controller.takePicture();

      if (!mounted) {
        return;
      }

      final bytes = await image.readAsBytes();

      setState(() {
        _capturedImage = image;
        _imageBytes = bytes;
        _hasResult = false;
        _errorMessage = null;
      });

      await _analyzeImage();
    } catch (e) {
      if (!mounted) {
        return;
      }

      setState(() {
        _errorMessage =
            'Unable to capture image.\n\n'
            'Error: $e';
      });
    }
  }

  // ============================================================
  // PICK IMAGE FROM DEVICE
  // ============================================================

  Future<void> _pickImage() async {
    try {
      final image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 90,
      );

      if (image == null) {
        return;
      }

      final bytes = await image.readAsBytes();

      if (!mounted) {
        return;
      }

      setState(() {
        _capturedImage = image;
        _imageBytes = bytes;
        _hasResult = false;
        _errorMessage = null;
      });

      await _analyzeImage();
    } catch (e) {
      if (!mounted) {
        return;
      }

      setState(() {
        _errorMessage =
            'Could not select the image.\n\n'
            'Error: $e';
      });
    }
  }

  // ============================================================
  // SEND IMAGE TO FASTAPI
  // ============================================================

  Future<void> _analyzeImage() async {
    if (_imageBytes == null || _imageBytes!.isEmpty) {
      if (!mounted) {
        return;
      }

      setState(() {
        _errorMessage = 'No image data available.';
      });

      return;
    }

    setState(() {
      _isAnalyzing = true;
      _hasResult = false;
      _errorMessage = null;
    });

    try {
      final uri = Uri.parse(apiUrl);

      final request = http.MultipartRequest(
        'POST',
        uri,
      );

      request.headers['Accept'] =
          'application/json';

      // --------------------------------------------------------
      // FILE NAME
      // --------------------------------------------------------

      final originalName =
          _capturedImage?.name.trim() ?? '';

      String filename;

      if (originalName.isNotEmpty) {
        filename = originalName;
      } else {
        filename = 'camera_capture.jpg';
      }

      final lowerName = filename.toLowerCase();

      if (!(lowerName.endsWith('.jpg') ||
          lowerName.endsWith('.jpeg') ||
          lowerName.endsWith('.png'))) {
        filename = 'camera_capture.jpg';
      }

      // --------------------------------------------------------
      // MULTIPART FILE
      // IMPORTANT: field name must be "file"
      // because FastAPI expects the uploaded file as "file".
      // --------------------------------------------------------

      request.files.add(
        http.MultipartFile.fromBytes(
          'file',
          _imageBytes!,
          filename: filename,
        ),
      );

      // --------------------------------------------------------
      // DEBUG LOG
      // --------------------------------------------------------

      debugPrint(
        '========================================',
      );

      debugPrint('AI REQUEST');
      debugPrint('URL: $apiUrl');
      debugPrint('Filename: $filename');
      debugPrint(
        'Image bytes: ${_imageBytes!.length}',
      );

      debugPrint(
        '========================================',
      );

      // --------------------------------------------------------
      // SEND REQUEST
      // --------------------------------------------------------

      final streamedResponse =
          await request.send();

      final response =
          await http.Response.fromStream(
        streamedResponse,
      );

      debugPrint(
        '========================================',
      );

      debugPrint('AI RESPONSE');
      debugPrint(
        'Status: ${response.statusCode}',
      );
      debugPrint(
        'Body: ${response.body}',
      );

      debugPrint(
        '========================================',
      );

      if (!mounted) {
        return;
      }

      // --------------------------------------------------------
      // HTTP ERROR
      // --------------------------------------------------------

      if (response.statusCode != 200) {
        String message =
            'AI server returned an error.';

        try {
          final errorData =
              jsonDecode(response.body);

          if (errorData is Map &&
              errorData['detail'] != null) {
            message =
                errorData['detail'].toString();
          }
        } catch (_) {
          if (response.body.isNotEmpty) {
            message = response.body;
          }
        }

        throw Exception(
          'HTTP ${response.statusCode}: $message',
        );
      }

      // --------------------------------------------------------
      // JSON RESPONSE
      // --------------------------------------------------------

      final data =
          jsonDecode(response.body);

      if (data is! Map) {
        throw Exception(
          'Invalid response from AI server.',
        );
      }

      // --------------------------------------------------------
      // SUCCESS
      // --------------------------------------------------------

      final success =
          data['success'] == true;

      if (!success) {
        setState(() {
          _isAnalyzing = false;
          _hasResult = false;

          _errorMessage =
              data['message']?.toString() ??
              'No waste object detected.';
        });

        return;
      }

      // ========================================================
      // READ BACKEND RESPONSE
      // ========================================================

      final wasteName =
          data['waste_name']?.toString() ??
          'Unknown Waste';

      final wasteType =
          data['waste_type']?.toString() ??
          'unknown';

      final category =
          data['category']?.toString() ??
          'UNKNOWN';

      final hazard =
          data['hazard']?.toString() ??
          'UNKNOWN';

      final confidencePercent =
          data['confidence_percent']
                  ?.toString() ??
              '0.0%';

      final bin =
          data['bin']?.toString() ??
          'MANUAL INSPECTION';

      final compartment =
          data['compartment']?.toString() ??
          'C8';

      final action =
          data['action']?.toString() ??
          'MANUAL INSPECTION';

      // ========================================================
      // UPDATE UI
      // ========================================================

      setState(() {
        _isAnalyzing = false;
        _hasResult = true;

        _wasteName = wasteName;
        _wasteType = wasteType;
        _category = category;
        _hazard = hazard;
        _confidence =
            confidencePercent;
        _bin = bin;
        _compartment =
            compartment;
        _action = action;
      });
    } catch (e) {
      if (!mounted) {
        return;
      }

      debugPrint(
        '========================================',
      );

      debugPrint('AI ERROR: $e');

      debugPrint(
        '========================================',
      );

      setState(() {
        _isAnalyzing = false;
        _hasResult = false;

        _errorMessage =
            'Could not connect to the AI backend.\n\n'
            'Make sure FastAPI is running at:\n'
            '$apiUrl\n\n'
            'Error: $e';
      });
    }
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          const Color(0xFF07111F),
      appBar: AppBar(
        backgroundColor:
            const Color(0xFF07111F),
        elevation: 0,
        title: const Text(
          'ROBOT VISION',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
          ),
          onPressed: () =>
              Navigator.pop(context),
        ),
        actions: [
          if (_cameraReady)
            IconButton(
              tooltip: 'Stop camera',
              icon: const Icon(
                Icons.videocam_off,
              ),
              onPressed: _stopCamera,
            ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding:
              const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              _buildHeader(),

              const SizedBox(height: 20),

              _buildVisionArea(),

              const SizedBox(height: 14),

              _buildCameraControls(),

              const SizedBox(height: 20),

              if (_errorMessage != null)
                _buildErrorCard(),

              if (_isAnalyzing)
                _buildAnalyzingCard(),

              if (_hasResult &&
                  !_isAnalyzing)
                _buildResultCard(),

              const SizedBox(height: 20),

              if (_hasResult &&
                  !_isAnalyzing)
                _buildDeployButton(),

              const SizedBox(height: 25),

              _buildPipeline(),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // HEADER
  // ============================================================

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius:
            BorderRadius.circular(20),
        gradient:
            const LinearGradient(
          colors: [
            Color(0xFF0D2A3D),
            Color(0xFF091522),
          ],
        ),
        border: Border.all(
          color: const Color(0xFF00E5FF)
              .withOpacity(0.18),
        ),
      ),
      child: const Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.smart_toy,
                color:
                    Color(0xFF00E5FF),
                size: 28,
              ),
              SizedBox(width: 10),
              Text(
                'ROBOT VISION CAMERA',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight:
                      FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),

          SizedBox(height: 12),

          Text(
            'Scan biomedical waste\nwith AI vision.',
            style: TextStyle(
              fontSize: 22,
              fontWeight:
                  FontWeight.bold,
              height: 1.2,
            ),
          ),

          SizedBox(height: 8),

          Text(
            'Capture or upload waste and let the trained '
            '23-class YOLO model identify the waste type, '
            'hazard level and correct disposal compartment.',
            style: TextStyle(
              color: Colors.white54,
              fontSize: 11,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // VISION AREA
  // ============================================================

  Widget _buildVisionArea() {
    return Container(
      width: double.infinity,
      height: 310,
      decoration: BoxDecoration(
        color:
            const Color(0xFF050C14),
        borderRadius:
            BorderRadius.circular(22),
        border: Border.all(
          color: const Color(0xFF00E5FF)
              .withOpacity(0.18),
        ),
      ),
      child: ClipRRect(
        borderRadius:
            BorderRadius.circular(22),
        child: _cameraReady
            ? _buildLiveCamera()
            : _buildCapturedOrEmptyState(),
      ),
    );
  }

  // ============================================================
  // LIVE CAMERA
  // ============================================================

  Widget _buildLiveCamera() {
    final controller =
        _cameraController!;

    return Stack(
      fit: StackFit.expand,
      children: [
        CameraPreview(controller),

        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter:
                  _VisionOverlayPainter(
                animationValue:
                    _scanController.value,
                active:
                    !_isAnalyzing,
              ),
            ),
          ),
        ),

        Positioned(
          top: 14,
          left: 14,
          child: _chip(
            Icons.circle,
            'LIVE CAMERA',
            Colors.redAccent,
          ),
        ),

        Positioned(
          top: 14,
          right: 14,
          child: _chip(
            Icons.memory,
            'YOLO AI',
            const Color(0xFF00E5FF),
          ),
        ),

        if (_isAnalyzing)
          Container(
            color:
                Colors.black.withOpacity(
              0.55,
            ),
            child: const Center(
              child: Column(
                mainAxisSize:
                    MainAxisSize.min,
                children: [
                  Icon(
                    Icons.psychology,
                    color:
                        Color(0xFF00E5FF),
                    size: 45,
                  ),
                  SizedBox(height: 10),
                  Text(
                    'AI ANALYZING...',
                    style: TextStyle(
                      fontWeight:
                          FontWeight.bold,
                      letterSpacing:
                          1.5,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'YOLO 23-CLASS MODEL',
                    style: TextStyle(
                      color:
                          Colors.white54,
                      fontSize: 9,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  // ============================================================
  // IMAGE / EMPTY STATE
  // ============================================================

  Widget _buildCapturedOrEmptyState() {
    if (_imageBytes != null) {
      return Stack(
        fit: StackFit.expand,
        children: [
          Image.memory(
            _imageBytes!,
            fit: BoxFit.cover,
          ),

          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter:
                    _VisionOverlayPainter(
                  animationValue:
                      _scanController.value,
                  active:
                  _isAnalyzing,
                ),
              ),
            ),
          ),

          Positioned(
            top: 14,
            left: 14,
            child: _chip(
              Icons.image,
              'CAPTURED IMAGE',
              const Color(0xFF00E5FF),
            ),
          ),
        ],
      );
    }

    return Column(
      mainAxisAlignment:
          MainAxisAlignment.center,
      children: [
        Icon(
          _cameraStarting
              ? Icons.hourglass_top
              : Icons.videocam,
          size: 58,
          color:
              const Color(0xFF00E5FF),
        ),

        const SizedBox(height: 14),

        Text(
          _cameraStarting
              ? 'STARTING CAMERA...'
              : 'ROBOT CAMERA OFFLINE',
          style: const TextStyle(
            fontWeight:
                FontWeight.bold,
            letterSpacing: 1,
          ),
        ),

        const SizedBox(height: 7),

        Padding(
          padding:
              const EdgeInsets.symmetric(
            horizontal: 30,
          ),
          child: Text(
            _cameraError ??
                'Start the live webcam or upload an image.',
            textAlign:
                TextAlign.center,
            style: const TextStyle(
              color: Colors.white38,
              fontSize: 11,
            ),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // CHIP
  // ============================================================

  Widget _chip(
    IconData icon,
    String text,
    Color color,
  ) {
    return Container(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color:
            const Color(0xFF07111F)
                .withOpacity(0.88),
        borderRadius:
            BorderRadius.circular(14),
        border: Border.all(
          color:
              color.withOpacity(0.35),
        ),
      ),
      child: Row(
        mainAxisSize:
            MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 9,
            color: color,
          ),
          const SizedBox(width: 5),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: 8,
              fontWeight:
                  FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildCameraControls() {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton.icon(
            onPressed:
                _cameraStarting ||
                        _isAnalyzing
                    ? null
                    : _cameraReady
                        ? _captureAndAnalyze
                        : _startCamera,
            icon: Icon(
              _cameraReady
                  ? Icons.camera_alt
                  : Icons.videocam,
            ),
            label: Text(
              _cameraReady
                  ? 'SCAN WASTE WITH CAMERA'
                  : 'START LIVE CAMERA',
            ),
            style:
                ElevatedButton.styleFrom(
              backgroundColor:
                  const Color(0xFF00E5FF),
              foregroundColor:
                  const Color(0xFF001018),
              shape:
                  RoundedRectangleBorder(
                borderRadius:
                    BorderRadius.circular(
                  13,
                ),
              ),
            ),
          ),
        ),

        const SizedBox(height: 10),

        SizedBox(
          width: double.infinity,
          height: 48,
          child: OutlinedButton.icon(
            onPressed:
                _isAnalyzing
                    ? null
                    : _pickImage,
            icon: const Icon(
              Icons.upload_file,
            ),
            label: const Text(
              'UPLOAD IMAGE FOR AI',
            ),
            style:
                OutlinedButton.styleFrom(
              foregroundColor:
                  const Color(0xFF00E5FF),
              side: BorderSide(
                color:
                    const Color(0xFF00E5FF)
                        .withOpacity(0.45),
              ),
              shape:
                  RoundedRectangleBorder(
                borderRadius:
                    BorderRadius.circular(
                  13,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }



  Widget _buildAnalyzingCard() {
    return Container(
      width: double.infinity,
      padding:
          const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color:
            const Color(0xFF0B1928),
        borderRadius:
            BorderRadius.circular(18),
        border: Border.all(
          color:
              const Color(0xFF00E5FF)
                  .withOpacity(0.2),
        ),
      ),
      child: const Row(
        children: [
          SizedBox(
            width: 24,
            height: 24,
            child:
                CircularProgressIndicator(
              strokeWidth: 2,
              color:
                  Color(0xFF00E5FF),
            ),
          ),

          SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  'AI CLASSIFICATION IN PROGRESS',
                  style: TextStyle(
                    color:
                        Color(0xFF00E5FF),
                    fontSize: 11,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),

                SizedBox(height: 4),

                Text(
                  'Sending image to trained YOLO model...',
                  style: TextStyle(
                    color:
                        Colors.white54,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // ERROR CARD
  // ============================================================

  Widget _buildErrorCard() {
    return Container(
      width: double.infinity,
      margin:
          const EdgeInsets.only(
        bottom: 15,
      ),
      padding:
          const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color:
            Colors.redAccent
                .withOpacity(0.08),
        borderRadius:
            BorderRadius.circular(16),
        border: Border.all(
          color:
              Colors.redAccent
                  .withOpacity(0.25),
        ),
      ),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.error_outline,
            color:
                Colors.redAccent,
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Text(
              _errorMessage!,
              style:
                  const TextStyle(
                color:
                    Colors.redAccent,
                fontSize: 11,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // RESULT CARD
  // ============================================================

  Widget _buildResultCard() {
    return Container(
      width: double.infinity,
      padding:
          const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color:
            const Color(0xFF0B1928),
        borderRadius:
            BorderRadius.circular(20),
        border: Border.all(
          color:
              Colors.greenAccent
                  .withOpacity(0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.verified,
                color:
                    Colors.greenAccent,
                size: 22,
              ),

              SizedBox(width: 8),

              Text(
                'AI CLASSIFICATION COMPLETE',
                style: TextStyle(
                  color:
                      Colors.greenAccent,
                  fontSize: 11,
                  fontWeight:
                      FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          Text(
            _wasteName,
            style: const TextStyle(
              fontSize: 24,
              fontWeight:
                  FontWeight.bold,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            _wasteType
                .replaceAll(
                  '_',
                  ' ',
                )
                .toUpperCase(),
            style:
                const TextStyle(
              color:
                  Colors.white38,
              fontSize: 9,
              letterSpacing: 1,
            ),
          ),

          const SizedBox(height: 15),

          Row(
            children: [
              Expanded(
                child: _resultItem(
                  'CATEGORY',
                  _category,
                  const Color(
                    0xFF00E5FF,
                  ),
                ),
              ),

              Expanded(
                child: _resultItem(
                  'CONFIDENCE',
                  _confidence,
                  Colors.greenAccent,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: _resultItem(
                  'HAZARD',
                  _hazard,
                  Colors.redAccent,
                ),
              ),

              Expanded(
                child: _resultItem(
                  'COMPARTMENT',
                  _compartment,
                  Colors.orangeAccent,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          _resultItem(
            'DISPOSAL',
            _bin,
            Colors.purpleAccent,
          ),

          const SizedBox(height: 12),

          Container(
            width: double.infinity,
            padding:
                const EdgeInsets.all(13),
            decoration:
                BoxDecoration(
              color: Colors.greenAccent
                  .withOpacity(0.05),
              borderRadius:
                  BorderRadius.circular(
                12,
              ),
              border: Border.all(
                color: Colors.greenAccent
                    .withOpacity(0.12),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.route,
                  color:
                      Colors.greenAccent,
                  size: 18,
                ),

                const SizedBox(
                  width: 10,
                ),

                Expanded(
                  child: Text(
                    _action,
                    style:
                        const TextStyle(
                      color:
                          Colors.greenAccent,
                      fontSize: 10,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
Widget _resultItem(
    String title,
    String value,
    Color color,
  ) {
    return Container(
      margin:
          const EdgeInsets.all(4),
      padding:
          const EdgeInsets.all(12),
      decoration:
          BoxDecoration(
        color:
            color.withOpacity(0.06),
        borderRadius:
            BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style:
                const TextStyle(
              color:
                  Colors.white38,
              fontSize: 8,
              fontWeight:
                  FontWeight.bold,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            value,
            maxLines: 2,
            overflow:
                TextOverflow.ellipsis,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight:
                  FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
// DEPLOY ROBOT
// ============================================================

Widget _buildDeployButton() {
  return SizedBox(
    width: double.infinity,
    height: 58,
    child: ElevatedButton.icon(
      onPressed: () {
        // Send AI classification to the robot system
        widget.onRobotDeploy(
          _wasteName,
          _category,
        );

        // Show deployment confirmation
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFF0B1928),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            content: Row(
              children: [
                const Icon(
                  Icons.smart_toy,
                  color: Color(0xFF00E5FF),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Robot deployed to collect $_wasteName',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            duration: const Duration(seconds: 2),
          ),
        );

        // Return to robot dashboard
        Future.delayed(
          const Duration(milliseconds: 700),
          () {
            if (mounted) {
              Navigator.pop(context);
            }
          },
        );
      },
      icon: const Icon(
        Icons.smart_toy,
        size: 24,
      ),
      label: const Text(
        'DEPLOY ROBOT FOR COLLECTION',
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 12,
          letterSpacing: 0.7,
        ),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF00E5FF),
        foregroundColor: const Color(0xFF001018),
        elevation: 8,
        shadowColor: const Color(0xFF00E5FF)
            .withOpacity(0.35),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
      ),
    ),
  );
}

  // ============================================================
  // PIPELINE
  // ============================================================

  Widget _buildPipeline() {
    final steps = [
      (
        '01',
        Icons.videocam,
        'LIVE VISION',
        'Robot camera observes waste',
      ),
      (
        '02',
        Icons.camera,
        'CAPTURE',
        'Image captured for AI',
      ),
      (
        '03',
        Icons.psychology,
        'AI CLASSIFY',
        '23-class YOLO model identifies waste',
      ),
      (
        '04',
        Icons.route,
        'DECISION',
        'Hazard and compartment determined',
      ),
      (
        '05',
        Icons.smart_toy,
        'COLLECT',
        'Robot moves to target',
      ),
      (
        '06',
        Icons.recycling,
        'SEGREGATE',
        'Waste sent to correct compartment',
      ),
    ];

    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        const Text(
          'ROBOT VISION PIPELINE',
          style: TextStyle(
            fontSize: 11,
            fontWeight:
                FontWeight.bold,
            letterSpacing: 1.2,
            color:
                Colors.white54,
          ),
        ),

        const SizedBox(height: 12),

        ...steps.map(
          (step) => Padding(
            padding:
                const EdgeInsets.only(
              bottom: 12,
            ),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration:
                      BoxDecoration(
                    color:
                        const Color(
                      0xFF00E5FF,
                    ).withOpacity(
                      0.08,
                    ),
                    borderRadius:
                        BorderRadius
                            .circular(
                      10,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      step.$1,
                      style:
                          const TextStyle(
                        color:
                            Color(
                          0xFF00E5FF,
                        ),
                        fontSize: 9,
                        fontWeight:
                            FontWeight
                                .bold,
                      ),
                    ),
                  ),
                ),

                const SizedBox(
                  width: 12,
                ),

                Icon(
                  step.$2,
                  size: 20,
                  color:
                      Colors.white54,
                ),

                const SizedBox(
                  width: 10,
                ),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment
                            .start,
                    children: [
                      Text(
                        step.$3,
                        style:
                            const TextStyle(
                          fontWeight:
                              FontWeight
                                  .bold,
                          fontSize: 11,
                        ),
                      ),

                      const SizedBox(
                        height: 2,
                      ),

                      Text(
                        step.$4,
                        style:
                            const TextStyle(
                          color:
                              Colors.white38,
                          fontSize: 9,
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
    );
  }
}

// ================================================================
// FUTURISTIC CAMERA OVERLAY
// ================================================================

class _VisionOverlayPainter
    extends CustomPainter {
  final double animationValue;
  final bool active;

  _VisionOverlayPainter({
    required this.animationValue,
    required this.active,
  });

  @override
  void paint(
    Canvas canvas,
    Size size,
  ) {
    final paint = Paint()
      ..color =
          const Color(0xFF00E5FF)
              .withOpacity(0.55)
      ..strokeWidth = 2
      ..style =
          PaintingStyle.stroke;

    const length = 28.0;

    const left = 28.0;
    final right =
        size.width - 28.0;
    const top = 55.0;
    final bottom =
        size.height - 55.0;

    // Top-left
    canvas.drawLine(
      const Offset(left, top),
      const Offset(
        left + length,
        top,
      ),
      paint,
    );

    canvas.drawLine(
      const Offset(left, top),
      const Offset(
        left,
        top + length,
      ),
      paint,
    );

    // Top-right
    canvas.drawLine(
      Offset(right, top),
      Offset(
        right - length,
        top,
      ),
      paint,
    );

    canvas.drawLine(
      Offset(right, top),
      Offset(
        right,
        top + length,
      ),
      paint,
    );

    // Bottom-left
    canvas.drawLine(
      Offset(left, bottom),
      Offset(
        left + length,
        bottom,
      ),
      paint,
    );

    canvas.drawLine(
      Offset(left, bottom),
      Offset(
        left,
        bottom - length,
      ),
      paint,
    );

    // Bottom-right
    canvas.drawLine(
      Offset(right, bottom),
      Offset(
        right - length,
        bottom,
      ),
      paint,
    );

    canvas.drawLine(
      Offset(right, bottom),
      Offset(
        right,
        bottom - length,
      ),
      paint,
    );

    // Scanning line
    if (active) {
      final y =
          55 +
          animationValue *
              (size.height - 110);

      final scanPaint = Paint()
        ..color =
            const Color(
          0xFF00E5FF,
        ).withOpacity(0.75)
        ..strokeWidth = 2;

      canvas.drawLine(
        Offset(left + 8, y),
        Offset(right - 8, y),
        scanPaint,
      );
    }
  }

  @override
  bool shouldRepaint(
    covariant
        _VisionOverlayPainter
            oldDelegate,
  ) {
    return oldDelegate
                .animationValue !=
            animationValue ||
        oldDelegate.active != active;
  }
}