import 'dart:async';
import 'package:flutter/material.dart';

class RobotMissionPage extends StatefulWidget {
  final String wasteName;
  final String category;

  const RobotMissionPage({
    super.key,
    required this.wasteName,
    required this.category,
  });

  @override
  State<RobotMissionPage> createState() =>
      _RobotMissionPageState();
}

class _RobotMissionPageState
    extends State<RobotMissionPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _robotController;

  Timer? _missionTimer;

  int _currentStep = 0;

  bool _missionComplete = false;

  final List<String> _steps = [
    'AI DECISION CONFIRMED',
    'ROBOT ACTIVATED',
    'NAVIGATING TO WASTE',
    'COLLECTING WASTE',
    'MOVING TO SEGREGATION',
    'WASTE SEGREGATED',
  ];

  final List<IconData> _stepIcons = [
    Icons.psychology,
    Icons.smart_toy,
    Icons.navigation,
    Icons.delete_outline,
    Icons.route,
    Icons.recycling,
  ];

  @override
  void initState() {
    super.initState();

    _robotController = AnimationController(
      vsync: this,
      duration: const Duration(
        milliseconds: 1200,
      ),
    )..repeat(reverse: true);

    _startMission();
  }

  @override
  void dispose() {
    _missionTimer?.cancel();
    _robotController.dispose();
    super.dispose();
  }

  // ============================================================
  // START AUTONOMOUS MISSION
  // ============================================================

  void _startMission() {
    _currentStep = 0;

    _missionTimer = Timer.periodic(
      const Duration(seconds: 2),
      (timer) {
        if (!mounted) {
          timer.cancel();
          return;
        }

        if (_currentStep < _steps.length - 1) {
          setState(() {
            _currentStep++;
          });
        } else {
          timer.cancel();

          setState(() {
            _missionComplete = true;
          });
        }
      },
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          const Color(0xFF050C14),

      appBar: AppBar(
        backgroundColor:
            const Color(0xFF050C14),
        elevation: 0,

        title: const Text(
          'AUTONOMOUS ROBOT',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),

        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding:
              const EdgeInsets.all(20),

          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,

            children: [
              _buildMissionHeader(),

              const SizedBox(height: 20),

              _buildRobotArena(),

              const SizedBox(height: 20),

              _buildWasteInformation(),

              const SizedBox(height: 20),

              _buildMissionProgress(),

              const SizedBox(height: 20),

              if (_missionComplete)
                _buildMissionComplete(),

              const SizedBox(height: 25),

              _buildSystemStatus(),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // HEADER
  // ============================================================

  Widget _buildMissionHeader() {
    return Container(
      width: double.infinity,
      padding:
          const EdgeInsets.all(20),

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
          color:
              const Color(0xFF00E5FF)
                  .withOpacity(0.2),
        ),
      ),

      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [
          Row(
            children: [
              const Icon(
                Icons.smart_toy,
                color:
                    Color(0xFF00E5FF),
                size: 28,
              ),

              const SizedBox(width: 10),

              const Expanded(
                child: Text(
                  'AUTONOMOUS COLLECTION MISSION',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight:
                        FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
              ),

              _statusChip(),
            ],
          ),

          const SizedBox(height: 15),

          Text(
            _missionComplete
                ? 'MISSION COMPLETE'
                : 'ROBOT MISSION ACTIVE',
            style: TextStyle(
              fontSize: 23,
              fontWeight:
                  FontWeight.bold,
              color: _missionComplete
                  ? Colors.greenAccent
                  : const Color(
                      0xFF00E5FF,
                    ),
            ),
          ),

          const SizedBox(height: 6),

          Text(
            _missionComplete
                ? 'Waste has been successfully collected and segregated.'
                : 'Autonomous robot is executing the AI-generated disposal plan.',
            style: const TextStyle(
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
  // STATUS CHIP
  // ============================================================

  Widget _statusChip() {
    return Container(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 6,
      ),

      decoration: BoxDecoration(
        color: _missionComplete
            ? Colors.greenAccent
                .withOpacity(0.08)
            : Colors.redAccent
                .withOpacity(0.08),

        borderRadius:
            BorderRadius.circular(20),

        border: Border.all(
          color: _missionComplete
              ? Colors.greenAccent
                  .withOpacity(0.3)
              : Colors.redAccent
                  .withOpacity(0.3),
        ),
      ),

      child: Row(
        mainAxisSize:
            MainAxisSize.min,

        children: [
          Icon(
            Icons.circle,
            size: 8,
            color: _missionComplete
                ? Colors.greenAccent
                : Colors.redAccent,
          ),

          const SizedBox(width: 5),

          Text(
            _missionComplete
                ? 'DONE'
                : 'LIVE',
            style: TextStyle(
              fontSize: 8,
              fontWeight:
                  FontWeight.bold,
              color: _missionComplete
                  ? Colors.greenAccent
                  : Colors.redAccent,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // ROBOT ARENA
  // ============================================================

  Widget _buildRobotArena() {
    return Container(
      width: double.infinity,
      height: 310,

      decoration: BoxDecoration(
        color:
            const Color(0xFF02070D),

        borderRadius:
            BorderRadius.circular(22),

        border: Border.all(
          color:
              const Color(0xFF00E5FF)
                  .withOpacity(0.18),
        ),
      ),

      child: Stack(
        children: [
          _buildGrid(),

          Positioned.fill(
            child: AnimatedBuilder(
              animation:
                  _robotController,

              builder:
                  (context, child) {
                return CustomPaint(
                  painter:
                      _RobotArenaPainter(
                    progress:
                        _robotController
                            .value,
                    step:
                        _currentStep,
                    complete:
                        _missionComplete,
                  ),
                );
              },
            ),
          ),

          Positioned(
            top: 15,
            left: 15,
            child: _arenaChip(
              Icons.sensors,
              'ROBOT VISION',
            ),
          ),

          Positioned(
            top: 15,
            right: 15,
            child: _arenaChip(
              Icons.gps_fixed,
              'AUTONOMOUS',
            ),
          ),

          Center(
            child: AnimatedBuilder(
              animation:
                  _robotController,

              builder:
                  (context, child) {
                final offset =
                    _robotController
                            .value *
                        8;

                return Transform.translate(
                  offset:
                      Offset(0, -offset),
                  child: child,
                );
              },

              child: _buildRobot(),
            ),
          ),

          Positioned(
            bottom: 15,
            left: 15,
            right: 15,
            child:
                _buildCurrentAction(),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // GRID
  // ============================================================

  Widget _buildGrid() {
    return CustomPaint(
      painter: _GridPainter(),
      size: Size.infinite,
    );
  }

  // ============================================================
  // ROBOT
  // ============================================================

  Widget _buildRobot() {
    return Column(
      mainAxisSize:
          MainAxisSize.min,

      children: [
        Container(
          width: 85,
          height: 65,

          decoration: BoxDecoration(
            gradient:
                const LinearGradient(
              colors: [
                Color(0xFF243B4A),
                Color(0xFF0B1928),
              ],
            ),

            borderRadius:
                BorderRadius.circular(18),

            border: Border.all(
              color:
                  const Color(0xFF00E5FF),
              width: 2,
            ),

            boxShadow: [
              BoxShadow(
                color:
                    const Color(
                  0xFF00E5FF,
                ).withOpacity(0.25),

                blurRadius: 25,

                spreadRadius: 2,
              ),
            ],
          ),

          child: Column(
            mainAxisAlignment:
                MainAxisAlignment.center,

            children: [
              const Icon(
                Icons.remove_red_eye,
                color:
                    Color(0xFF00E5FF),
                size: 25,
              ),

              const SizedBox(height: 4),

              Container(
                width: 42,
                height: 4,

                decoration:
                    BoxDecoration(
                  color:
                      const Color(
                    0xFF00E5FF,
                  ),

                  borderRadius:
                      BorderRadius.circular(
                    5,
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 5),

        Row(
          mainAxisSize:
              MainAxisSize.min,

          children: [
            _wheel(),
            const SizedBox(width: 45),
            _wheel(),
          ],
        ),
      ],
    );
  }

  Widget _wheel() {
    return Container(
      width: 16,
      height: 20,

      decoration: BoxDecoration(
        color:
            const Color(0xFF1C2A34),

        borderRadius:
            BorderRadius.circular(5),

        border: Border.all(
          color:
              Colors.white24,
        ),
      ),
    );
  }

  // ============================================================
  // ARENA CHIP
  // ============================================================

  Widget _arenaChip(
    IconData icon,
    String text,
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
                .withOpacity(0.9),

        borderRadius:
            BorderRadius.circular(14),

        border: Border.all(
          color:
              const Color(0xFF00E5FF)
                  .withOpacity(0.25),
        ),
      ),

      child: Row(
        mainAxisSize:
            MainAxisSize.min,

        children: [
          Icon(
            icon,
            size: 11,
            color:
                const Color(0xFF00E5FF),
          ),

          const SizedBox(width: 5),

          Text(
            text,
            style: const TextStyle(
              color:
                  Color(0xFF00E5FF),
              fontSize: 8,
              fontWeight:
                  FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // CURRENT ACTION
  // ============================================================

  Widget _buildCurrentAction() {
    return Container(
      padding:
          const EdgeInsets.all(12),

      decoration: BoxDecoration(
        color:
            const Color(0xFF07111F)
                .withOpacity(0.94),

        borderRadius:
            BorderRadius.circular(13),

        border: Border.all(
          color:
              const Color(0xFF00E5FF)
                  .withOpacity(0.2),
        ),
      ),

      child: Row(
        children: [
          Icon(
            _missionComplete
                ? Icons.check_circle
                : _stepIcons[_currentStep],
            color: _missionComplete
                ? Colors.greenAccent
                : const Color(
                    0xFF00E5FF,
                  ),
            size: 20,
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                Text(
                  _missionComplete
                      ? 'MISSION COMPLETE'
                      : _steps[_currentStep],
                  style: TextStyle(
                    color:
                        _missionComplete
                            ? Colors.greenAccent
                            : const Color(
                                0xFF00E5FF,
                              ),
                    fontSize: 10,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 3),

                Text(
                  _missionDescription(),
                  style: const TextStyle(
                    color:
                        Colors.white54,
                    fontSize: 9,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _missionDescription() {
    switch (_currentStep) {
      case 0:
        return 'AI disposal decision received.';
      case 1:
        return 'Robot systems and navigation activated.';
      case 2:
        return 'Robot navigating toward detected waste.';
      case 3:
        return 'Robot collecting identified biomedical waste.';
      case 4:
        return 'Transporting waste to assigned compartment.';
      case 5:
        return 'Waste placed into correct segregation compartment.';
      default:
        return 'System operating normally.';
    }
  }

  // ============================================================
  // WASTE INFORMATION
  // ============================================================

  Widget _buildWasteInformation() {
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
              Colors.white10,
        ),
      ),

      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [
          const Text(
            'TARGET WASTE',
            style: TextStyle(
              color:
                  Colors.white38,
              fontSize: 9,
              fontWeight:
                  FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),

          const SizedBox(height: 10),

          Row(
            children: [
              Container(
                width: 48,
                height: 48,

                decoration:
                    BoxDecoration(
                  color:
                      const Color(
                    0xFF00E5FF,
                  ).withOpacity(0.08),

                  borderRadius:
                      BorderRadius.circular(
                    13,
                  ),
                ),

                child: const Icon(
                  Icons.delete_outline,
                  color:
                      Color(0xFF00E5FF),
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [
                    Text(
                      widget.wasteName,
                      style:
                          const TextStyle(
                        fontSize: 17,
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      widget.category
                          .toUpperCase(),
                      style:
                          const TextStyle(
                        color:
                            Color(
                          0xFF00E5FF,
                        ),
                        fontSize: 9,
                        fontWeight:
                            FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ============================================================
  // MISSION PROGRESS
  // ============================================================

  Widget _buildMissionProgress() {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,

      children: [
        const Text(
          'MISSION PROGRESS',
          style: TextStyle(
            color:
                Colors.white54,
            fontSize: 11,
            fontWeight:
                FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),

        const SizedBox(height: 14),

        ...List.generate(
          _steps.length,
          (index) {
            final completed =
                index <= _currentStep;

            final current =
                index == _currentStep &&
                !_missionComplete;

            return Padding(
              padding:
                  const EdgeInsets.only(
                bottom: 10,
                  ),
                  child: Row(
                children: [
                  Container(
                    width: 35,
                    height: 35,

                    decoration:
                        BoxDecoration(
                      color: completed
                          ? const Color(
                              0xFF00E5FF,
                            ).withOpacity(
                              0.1,
                            )
                          : Colors.white
                              .withOpacity(
                              0.03,
                            ),

                      borderRadius:
                          BorderRadius.circular(
                        10,
                      ),

                      border: Border.all(
                        color: completed
                            ? const Color(
                                0xFF00E5FF,
                              ).withOpacity(
                                0.35,
                              )
                            : Colors.white10,
                      ),
                    ),

                    child: Icon(
                      completed
                          ? Icons.check
                          : _stepIcons[index],
                      size: 17,
                      color: completed
                          ? const Color(
                              0xFF00E5FF,
                            )
                          : Colors.white30,
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: Text(
                      _steps[index],
                      style: TextStyle(
                        color: completed
                            ? Colors.white
                            : Colors.white30,
                        fontSize: 10,
                        fontWeight:
                            current
                                ? FontWeight.bold
                                : FontWeight.normal,
                      ),
                    ),
                  ),

                  if (current)
                    const SizedBox(
                      width: 14,
                      height: 14,
                      child:
                          CircularProgressIndicator(
                        strokeWidth: 2,
                        color:
                            Color(
                          0xFF00E5FF,
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  // ============================================================
  // MISSION COMPLETE
  // ============================================================

  Widget _buildMissionComplete() {
    return Container(
      width: double.infinity,
      padding:
          const EdgeInsets.all(20),

      decoration: BoxDecoration(
        gradient:
            const LinearGradient(
          colors: [
            Color(0xFF0A2A24),
            Color(0xFF071A18),
          ],
        ),

        borderRadius:
            BorderRadius.circular(18),

        border: Border.all(
          color:
              Colors.greenAccent
                  .withOpacity(0.3),
        ),
      ),

      child: Column(
        children: [
          const Icon(
            Icons.verified,
            color:
                Colors.greenAccent,
            size: 45,
          ),

          const SizedBox(height: 10),

          const Text(
            'MISSION SUCCESSFUL',
            style: TextStyle(
              color:
                  Colors.greenAccent,
              fontSize: 15,
              fontWeight:
                  FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),

          const SizedBox(height: 7),

          Text(
            '${widget.wasteName} successfully processed.',
            textAlign:
                TextAlign.center,
            style: const TextStyle(
              color:
                  Colors.white60,
              fontSize: 10,
            ),
          ),

          const SizedBox(height: 16),

          SizedBox(
            width: double.infinity,
            height: 45,

            child: OutlinedButton.icon(
              onPressed: () {
                Navigator.pop(context);
              },

              icon: const Icon(
                Icons.arrow_back,
              ),

              label: const Text(
                'RETURN TO CONTROL CENTER',
              ),

              style:
                  OutlinedButton.styleFrom(
                foregroundColor:
                    Colors.greenAccent,

                side: BorderSide(
                  color:
                      Colors.greenAccent
                          .withOpacity(
                    0.4,
                  ),
                ),

                shape:
                    RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(
                    12,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // SYSTEM STATUS
  // ============================================================

  Widget _buildSystemStatus() {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,

      children: [
        const Text(
          'SYSTEM STATUS',
          style: TextStyle(
            color:
                Colors.white54,
            fontSize: 11,
            fontWeight:
                FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),

        const SizedBox(height: 12),

        Row(
          children: [
            Expanded(
              child: _statusItem(
                Icons.memory,
                'AI MODEL',
                'ONLINE',
              ),
            ),

            Expanded(
              child: _statusItem(
                Icons.sensors,
                'SENSORS',
                'ACTIVE',
              ),
            ),

            Expanded(
              child: _statusItem(
                Icons.smart_toy,
                'ROBOT',
                _missionComplete
                    ? 'IDLE'
                    : 'ACTIVE',
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _statusItem(
    IconData icon,
    String title,
    String value,
  ) {
    return Container(
      margin:
          const EdgeInsets.only(
        right: 6,
      ),

      padding:
          const EdgeInsets.all(12),

      decoration: BoxDecoration(
        color:
            const Color(0xFF0B1928),

        borderRadius:
            BorderRadius.circular(12),
      ),

      child: Column(
        children: [
          Icon(
            icon,
            color:
                const Color(0xFF00E5FF),
            size: 20,
          ),

          const SizedBox(height: 6),

          Text(
            title,
            style: const TextStyle(
              color:
                  Colors.white38,
              fontSize: 7,
              fontWeight:
                  FontWeight.bold,
            ),
          ),

          const SizedBox(height: 3),

          Text(
            value,
            style: const TextStyle(
              color:
                  Colors.greenAccent,
              fontSize: 8,
              fontWeight:
                  FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

// ================================================================
// GRID PAINTER
// ================================================================

class _GridPainter extends CustomPainter {
  @override
  void paint(
    Canvas canvas,
    Size size,
  ) {
    final paint = Paint()
      ..color =
          const Color(0xFF00E5FF)
              .withOpacity(0.045)
      ..strokeWidth = 1;

    const spacing = 25.0;

    for (
      double x = 0;
      x < size.width;
      x += spacing
    ) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        paint,
      );
    }

    for (
      double y = 0;
      y < size.height;
      y += spacing
    ) {
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(
    covariant CustomPainter oldDelegate,
  ) {
    return false;
  }
}

// ================================================================
// ROBOT ARENA PAINTER
// ================================================================

class _RobotArenaPainter
    extends CustomPainter {
  final double progress;
  final int step;
  final bool complete;

  _RobotArenaPainter({
    required this.progress,
    required this.step,
    required this.complete,
  });

  @override
  void paint(
    Canvas canvas,
    Size size,
  ) {
    final center =
        Offset(
          size.width / 2,
          size.height / 2,
        );

    final paint = Paint()
      ..style =
          PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color =
          const Color(0xFF00E5FF)
              .withOpacity(0.18);

    // ------------------------------------------------------------
    // RADAR CIRCLES
    // ------------------------------------------------------------

    for (
      double radius = 45;
      radius <= 110;
      radius += 32
    ) {
      canvas.drawCircle(
        center,
        radius,
        paint,
      );
    }

    // ------------------------------------------------------------
    // CROSSHAIR
    // ------------------------------------------------------------

    canvas.drawLine(
      Offset(
        center.dx - 120,
        center.dy,
      ),
      Offset(
        center.dx + 120,
        center.dy,
      ),
      paint,
    );

    canvas.drawLine(
      Offset(
        center.dx,
        center.dy - 120,
      ),
      Offset(
        center.dx,
        center.dy + 120,
      ),
      paint,
    );

    // ------------------------------------------------------------
    // TARGET
    // ------------------------------------------------------------

    final targetPaint = Paint()
      ..color =
          Colors.orangeAccent
              .withOpacity(0.75)
      ..style =
          PaintingStyle.fill;

    final target =
        Offset(
          size.width - 65,
          size.height - 85,
        );

    canvas.drawCircle(
      target,
      15,
      targetPaint,
    );

    final targetRing = Paint()
      ..color =
          Colors.orangeAccent
              .withOpacity(0.3)
      ..style =
          PaintingStyle.stroke
      ..strokeWidth = 2;

    canvas.drawCircle(
      target,
      27,
      targetRing,
    );

    // ------------------------------------------------------------
    // PATH TO TARGET
    // ------------------------------------------------------------

    final pathPaint = Paint()
      ..color =
          const Color(0xFF00E5FF)
              .withOpacity(0.22)
      ..style =
          PaintingStyle.stroke
      ..strokeWidth = 2;

    final path = Path();

    path.moveTo(
      center.dx,
      center.dy,
    );

    path.lineTo(
      target.dx,
      target.dy,
    );

    canvas.drawPath(
      path,
      pathPaint,
    );

    // ------------------------------------------------------------
    // SCANNING BEAM
    // ------------------------------------------------------------

    if (!complete) {
      final angle =
          progress *
              6.283185;

      final beamEnd =
          Offset(
        center.dx +
            105 *
                _cos(angle),
        center.dy +
            105 *
                _sin(angle),
      );

      final beamPaint = Paint()
        ..color =
            const Color(0xFF00E5FF)
                .withOpacity(0.45)
        ..strokeWidth = 2;

      canvas.drawLine(
        center,
        beamEnd,
        beamPaint,
      );
    }

    // ------------------------------------------------------------
    // TARGET LABEL
    // ------------------------------------------------------------

    final textPainter =
        TextPainter(
      text: const TextSpan(
        text: 'TARGET',
        style: TextStyle(
          color:
              Colors.orangeAccent,
          fontSize: 8,
          fontWeight:
              FontWeight.bold,
          letterSpacing: 1,
        ),
      ),
      textDirection:
          TextDirection.ltr,
    );

    textPainter.layout();

    textPainter.paint(
      canvas,
      Offset(
        target.dx -
            textPainter.width / 2,
        target.dy + 34,
      ),
    );
  }

  double _cos(double value) {
    // Small approximation without
    // importing dart:math.
    return _cosTable(value);
  }

  double _sin(double value) {
    return _sinTable(value);
  }

  double _cosTable(double value) {
    return value >= 1.57 && value <= 4.71
        ? -0.7
        : 0.7;
  }

  double _sinTable(double value) {
    if (value >= 0 &&
        value < 1.57) {
      return 0.7;
    }

    if (value >= 4.71 &&
        value <= 6.28) {
      return -0.7;
    }

    return -0.7;
  }

  @override
  bool shouldRepaint(
    covariant _RobotArenaPainter
        oldDelegate,
  ) {
    return oldDelegate.progress !=
            progress ||
        oldDelegate.step != step ||
        oldDelegate.complete !=
            complete;
  }
}