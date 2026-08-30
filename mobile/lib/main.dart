import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'ai_classifier.dart';

void main() {
  runApp(const SmartMedicalWasteApp());
}

class SmartMedicalWasteApp extends StatelessWidget {
  const SmartMedicalWasteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Smart Medical Waste',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF07111F),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF00E5FF),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const DashboardPage(),
    );
  }
}

// ================================================================
// MISSION STATES
// ================================================================

enum MissionState {
  idle,
  scanning,
  detected,
  moving,
  collecting,
  segregating,
  completed,
}

// ================================================================
// DASHBOARD
// ================================================================

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage>
    with TickerProviderStateMixin {
  // Robot movement controller.
  // 8 seconds gives the robot a slower and more realistic movement.
  late final AnimationController _robotController;

  // Used for pulsing waste / live indicators.
  late final AnimationController _pulseController;

  MissionState _missionState = MissionState.idle;

  Timer? _missionTimer;

  int _missionStep = 0;

  String _detectedWaste = 'Used Syringe';
  String _wasteCategory = 'SHARPS';

  final List<MissionState> _missionSequence = [
    MissionState.scanning,
    MissionState.detected,
    MissionState.moving,
    MissionState.collecting,
    MissionState.segregating,
    MissionState.completed,
  ];

  @override
  void initState() {
    super.initState();

    // ============================================================
    // ROBOT MOVEMENT
    // ============================================================

    _robotController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    );

    // ============================================================
    // PULSE EFFECT
    // ============================================================

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _missionTimer?.cancel();
    _robotController.dispose();
    _pulseController.dispose();

    super.dispose();
  }

  // AI → ROBOT CONNECTION
// ==============================================================

void _handleRobotDeploy({
  required String wasteName,
  required String category,
}) {
  setState(() {
    _detectedWaste = wasteName;
    _wasteCategory = category;

    // Start robot mission from the beginning
    _missionStep = 0;
    _missionState = MissionState.scanning;
  });

  debugPrint('========================================');
  debugPrint('ROBOT MISSION STARTED');
  debugPrint('Waste: $wasteName');
  debugPrint('Category: $category');
  debugPrint('Mission Step: 0');
  debugPrint('State: SCANNING');
  debugPrint('========================================');

  // Start the mission timer
  _startMissionTimer();

  // Show deployment confirmation
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        '🤖 ROBOT-01 deployed for $wasteName',
      ),
      duration: const Duration(seconds: 2),
    ),
  );
}

// ==============================================================
// MISSION TIMER
// ==============================================================
  // ==============================================================
  // MISSION TIMER
  // ==============================================================

  void _startMissionTimer() {
    _missionTimer?.cancel();

    _missionTimer = Timer.periodic(
      const Duration(seconds: 3),
      (timer) {
        if (!mounted) {
          timer.cancel();
          return;
        }

        if (_missionStep >= _missionSequence.length - 1) {
          timer.cancel();

          setState(() {
            _missionState = MissionState.completed;
          });

          return;
        }

        setState(() {
          _missionStep++;
          _missionState = _missionSequence[_missionStep];
        });

        // Start the slow robot movement when mission reaches MOVE.
        if (_missionState == MissionState.moving) {
          _robotController
            ..reset()
            ..forward();
        }
      },
    );
  }

  // ==============================================================
  // MANUAL MISSION
  // ==============================================================

  void _startManualMission() {
    setState(() {
      _detectedWaste = 'Used Syringe';
      _wasteCategory = 'SHARPS';
      _missionStep = 0;
      _missionState = MissionState.scanning;
    });

    _startMissionTimer();
  }

  // ==============================================================
  // RESET
  // ==============================================================

  void _resetMission() {
    _missionTimer?.cancel();
    _robotController.reset();

    setState(() {
      _missionStep = 0;
      _missionState = MissionState.idle;
    });
  }

  // ==============================================================
  // MAIN DASHBOARD
  // ==============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),

              const SizedBox(height: 25),

              _buildHero(),

              const SizedBox(height: 22),

              _buildLiveMap(),

              const SizedBox(height: 22),

              _buildMissionPanel(),

              const SizedBox(height: 22),

              const Text(
                'LIVE WASTE STATUS',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                  color: Colors.white70,
                ),
              ),

              const SizedBox(height: 12),

              _buildStatusCards(),

              const SizedBox(height: 22),

              _buildClassifierCard(),

              const SizedBox(height: 22),

              const Text(
                "TODAY'S ACTIVITY",
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                  color: Colors.white70,
                ),
              ),

              const SizedBox(height: 12),

              _buildActivityCard(),

              const SizedBox(height: 30),

              const Center(
                child: Text(
                  'AI • IoT • ROBOTICS • SMART HEALTHCARE',
                  style: TextStyle(
                    color: Colors.white30,
                    fontSize: 10,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==============================================================
  // HEADER
  // ==============================================================

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFF00E5FF).withOpacity(0.12),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(
            Icons.biotech,
            color: Color(0xFF00E5FF),
            size: 30,
          ),
        ),

        const SizedBox(width: 12),

        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'SMART MEDICAL WASTE',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
              SizedBox(height: 3),
              Text(
                'AI-POWERED HOSPITAL WASTE MANAGEMENT',
                style: TextStyle(
                  fontSize: 9,
                  color: Colors.white54,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ),

        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 9,
            vertical: 6,
          ),
          decoration: BoxDecoration(
            color: Colors.greenAccent.withOpacity(0.08),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Colors.greenAccent.withOpacity(0.2),
            ),
          ),
          child: const Row(
            children: [
              Icon(
                Icons.circle,
                color: Colors.greenAccent,
                size: 7,
              ),
              SizedBox(width: 5),
              Text(
                'LIVE',
                style: TextStyle(
                  color: Colors.greenAccent,
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ==============================================================
  // HERO
  // ==============================================================

  Widget _buildHero() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF0D2A3D),
            Color(0xFF091522),
          ],
        ),
        border: Border.all(
          color: const Color(0xFF00E5FF).withOpacity(0.18),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'SMART WASTE CONTROL',
                  style: TextStyle(
                    color: Color(0xFF00E5FF),
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),

                const SizedBox(height: 9),

                const Text(
                  'Hospital Waste.\nHandled Intelligently.',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    height: 1.15,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  _missionState == MissionState.idle
                      ? 'AI monitoring active • Robot fleet ready'
                      : _statusText(),
                  style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 10),

          _buildFloatingRobot(),
        ],
      ),
    );
  }

  // ==============================================================
  // FLOATING ROBOT
  // ==============================================================

  Widget _buildFloatingRobot() {
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        final movement =
            math.sin(_pulseController.value * math.pi) * 4;

        return Transform.translate(
          offset: Offset(0, -movement),
          child: const Icon(
            Icons.smart_toy,
            size: 85,
            color: Color(0xFF00E5FF),
          ),
        );
      },
    );
  }

  // ==============================================================
  // LIVE HOSPITAL MAP
  // ==============================================================

// ==============================================================
// LIVE HOSPITAL MAP + ROBOT TELEMETRY
// ==============================================================

Widget _buildLiveMap() {
  final missionRunning =
      _missionState != MissionState.idle &&
      _missionState != MissionState.completed;

  return Container(
    width: double.infinity,
    height: 445,
    decoration: BoxDecoration(
      color: const Color(0xFF050C14),
      borderRadius: BorderRadius.circular(22),
      border: Border.all(
        color: const Color(0xFF00E5FF).withOpacity(0.18),
      ),
    ),
    child: Stack(
      children: [
        // ========================================================
        // MAP
        // ========================================================

        Positioned.fill(
          child: AnimatedBuilder(
            animation: Listenable.merge([
              _robotController,
              _pulseController,
            ]),
            builder: (context, child) {
              return CustomPaint(
                painter: HospitalMapPainter(
                  missionState: _missionState,
                  animationValue: _robotController.value,
                  pulseValue: _pulseController.value,
                ),
              );
            },
          ),
        ),

        // ========================================================
        // MAP HEADER
        // ========================================================

        Positioned(
          top: 18,
          left: 18,
          child: Row(
            children: [
              const Icon(
                Icons.map_outlined,
                color: Color(0xFF00E5FF),
                size: 20,
              ),

              const SizedBox(width: 8),

              const Text(
                'LIVE HOSPITAL MAP',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ),

        // ========================================================
        // REAL-TIME BADGE
        // ========================================================

        Positioned(
          top: 18,
          right: 18,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 9,
              vertical: 5,
            ),
            decoration: BoxDecoration(
              color: Colors.greenAccent.withOpacity(0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.greenAccent.withOpacity(0.15),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.greenAccent,
                  ),
                ),

                const SizedBox(width: 5),

                const Text(
                  'REAL-TIME',
                  style: TextStyle(
                    color: Colors.greenAccent,
                    fontSize: 8,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),

        // ========================================================
        // ROBOT TELEMETRY
        // ========================================================

        Positioned(
          left: 15,
          right: 15,
          bottom: 68,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 11,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFF07111F).withOpacity(0.96),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: const Color(0xFF00E5FF).withOpacity(0.16),
              ),
            ),
            child: Row(
              children: [
                // Robot icon
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: const Color(0xFF00E5FF)
                        .withOpacity(0.10),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.smart_toy,
                    color: Color(0xFF00E5FF),
                    size: 20,
                  ),
                ),

                const SizedBox(width: 10),

                // Robot name
                const Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ROBOT-01',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.8,
                        ),
                      ),

                      SizedBox(height: 3),

                      Text(
                        'AUTONOMOUS UNIT',
                        style: TextStyle(
                          color: Colors.white38,
                          fontSize: 7,
                          letterSpacing: 0.7,
                        ),
                      ),
                    ],
                  ),
                ),

                // Online status
                _telemetryItem(
                  icon: Icons.circle,
                  value: missionRunning
                      ? 'ACTIVE'
                      : 'ONLINE',
                  color: Colors.greenAccent,
                ),

                const SizedBox(width: 12),

                // Battery
                _telemetryItem(
                  icon: Icons.battery_6_bar,
                  value: '87%',
                  color: Colors.greenAccent,
                ),

                const SizedBox(width: 12),

                // Signal
                _telemetryItem(
                  icon: Icons.wifi,
                  value: 'STRONG',
                  color: const Color(0xFF00E5FF),
                ),
              ],
            ),
          ),
        ),

        // ========================================================
        // MAP LEGEND
        // ========================================================

        Positioned(
          bottom: 15,
          left: 15,
          right: 15,
          child: _buildMapLegend(),
        ),
      ],
    ),
  );
}

// ==============================================================
// TELEMETRY ITEM
// ==============================================================

Widget _telemetryItem({
  required IconData icon,
  required String value,
  required Color color,
}) {
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(
        icon,
        size: 9,
        color: color,
      ),

      const SizedBox(width: 4),

      Text(
        value,
        style: TextStyle(
          color: color,
          fontSize: 8,
          fontWeight: FontWeight.bold,
        ),
      ),
    ],
  );
}

  // ==============================================================
  // MAP LEGEND
  // ==============================================================

  Widget _buildMapLegend() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF07111F).withOpacity(0.94),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.white.withOpacity(0.07),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _legendItem(
            Icons.local_hospital,
            'Hospital',
            Colors.white,
          ),
          _legendItem(
            Icons.warning_rounded,
            'Waste',
            Colors.redAccent,
          ),
          _legendItem(
            Icons.smart_toy,
            'Robot',
            const Color(0xFF00E5FF),
          ),
          _legendItem(
            Icons.recycling,
            'Segregation',
            Colors.purpleAccent,
          ),
        ],
      ),
    );
  }

  Widget _legendItem(
    IconData icon,
    String text,
    Color color,
  ) {
    return Row(
      children: [
        Icon(
          icon,
          size: 15,
          color: color,
        ),
        const SizedBox(width: 4),
        Text(
          text,
          style: const TextStyle(
            fontSize: 9,
            color: Colors.white60,
          ),
        ),
      ],
    );
  }

  // ==============================================================
  // MISSION PANEL
  // ==============================================================

  Widget _buildMissionPanel() {
    final running =
        _missionState != MissionState.idle &&
        _missionState != MissionState.completed;

    final completed =
        _missionState == MissionState.completed;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF0B1928),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFF00E5FF).withOpacity(0.15),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.route,
                color: Color(0xFF00E5FF),
                size: 22,
              ),

              const SizedBox(width: 10),

              const Text(
                'AUTONOMOUS MISSION',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),

              const Spacer(),

              Text(
                _wasteCategory,
                style: const TextStyle(
                  color: Color(0xFF00E5FF),
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          _buildMissionSteps(),

          const SizedBox(height: 15),

          // ==============================================================
// MISSION TARGET / COMPLETION STATUS
// ==============================================================

AnimatedSwitcher(
  duration: const Duration(milliseconds: 500),
  child: _missionState == MissionState.completed
      ? Container(
          key: const ValueKey('completed'),
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.greenAccent.withOpacity(0.08),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: Colors.greenAccent.withOpacity(0.30),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.greenAccent.withOpacity(0.15),
                ),
                child: const Icon(
                  Icons.check_circle,
                  color: Colors.greenAccent,
                  size: 27,
                ),
              ),

              const SizedBox(width: 12),

              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'MISSION COMPLETE',
                      style: TextStyle(
                        color: Colors.greenAccent,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),

                    SizedBox(height: 4),

                    Text(
                      'Waste successfully collected and segregated.',
                      style: TextStyle(
                        color: Colors.white60,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),

              const Icon(
                Icons.verified,
                color: Colors.greenAccent,
                size: 22,
              ),
            ],
          ),
        )
      : Text(
          'Target: $_detectedWaste',
          key: const ValueKey('target'),
          style: const TextStyle(
            color: Colors.white54,
            fontSize: 11,
          ),
        ),
),

          const SizedBox(height: 15),

          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: running
                  ? null
                  : completed
                      ? _resetMission
                      : _startManualMission,
              icon: Icon(
                completed
                    ? Icons.restart_alt
                    : Icons.play_arrow,
              ),
              label: Text(
                completed
                    ? 'RUN NEW MISSION'
                    : 'START AI MISSION',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    const Color(0xFF00E5FF),
                foregroundColor:
                    const Color(0xFF001018),
                disabledBackgroundColor:
                    Colors.white12,
                disabledForegroundColor:
                    Colors.white38,
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(13),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==============================================================
  // MISSION STEPS
  // ==============================================================

  Widget _buildMissionSteps() {
    final steps = [
      ('SCAN', MissionState.scanning),
      ('DETECT', MissionState.detected),
      ('MOVE', MissionState.moving),
      ('COLLECT', MissionState.collecting),
      ('SEGREGATE', MissionState.segregating),
      ('DONE', MissionState.completed),
    ];

    return SizedBox(
      height: 58,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: steps.length,
        separatorBuilder: (_, __) {
          return const Padding(
            padding:
                EdgeInsets.symmetric(horizontal: 5),
            child: Icon(
              Icons.chevron_right,
              color: Colors.white24,
              size: 16,
            ),
          );
        },
        itemBuilder: (context, index) {
          final reached =
              _missionStep >= index &&
              _missionState != MissionState.idle;

          return Column(
            mainAxisAlignment:
                MainAxisAlignment.center,
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: reached
                      ? const Color(0xFF00E5FF)
                          .withOpacity(0.2)
                      : Colors.white10,
                  border: Border.all(
                    color: reached
                        ? const Color(0xFF00E5FF)
                        : Colors.white12,
                  ),
                ),
                child: Icon(
                  reached
                      ? Icons.check
                      : Icons.circle,
                  size: 14,
                  color: reached
                      ? const Color(0xFF00E5FF)
                      : Colors.white24,
                ),
              ),

              const SizedBox(height: 5),

              Text(
                steps[index].$1,
                style: TextStyle(
                  fontSize: 8,
                  fontWeight: FontWeight.bold,
                  color: reached
                      ? const Color(0xFF00E5FF)
                      : Colors.white38,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // ==============================================================
  // STATUS CARDS
  // ==============================================================

  Widget _buildStatusCards() {
    return Row(
      children: [
        Expanded(
          child: _buildStatusCard(
            icon: Icons.check_circle_outline,
            value: '12',
            label: 'NORMAL',
            color: Colors.greenAccent,
          ),
        ),

        const SizedBox(width: 10),

        Expanded(
          child: _buildStatusCard(
            icon: Icons.warning_amber_rounded,
            value: '04',
            label: 'WARNING',
            color: Colors.amberAccent,
          ),
        ),

        const SizedBox(width: 10),

        Expanded(
          child: _buildStatusCard(
            icon: Icons.error_outline,
            value: '02',
            label: 'CRITICAL',
            color: Colors.redAccent,
          ),
        ),
      ],
    );
  }

  Widget _buildStatusCard({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 16,
        horizontal: 8,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF0B1928),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withOpacity(0.15),
        ),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: color,
            size: 22,
          ),

          const SizedBox(height: 8),

          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 3),

          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 9,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // ==============================================================
  // AI CLASSIFIER
  // ==============================================================

  Widget _buildClassifierCard() {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) {
              return AIClassifierPage(
                onRobotDeploy: (
                  wasteName,
                  category,
                ) {
                  _handleRobotDeploy(
                    wasteName: wasteName,
                    category: category,
                  );
                },
              );
            },
          ),
        );
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF0B1928),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: Colors.white.withOpacity(0.08),
          ),
        ),
        child: const Row(
          children: [
            Icon(
              Icons.camera_alt_outlined,
              color: Color(0xFF00E5FF),
              size: 32,
            ),

            SizedBox(width: 15),

            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Text(
                    'AI WASTE CLASSIFIER',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),

                  SizedBox(height: 5),

                  Text(
                    'Scan → Identify → Deploy Robot',
                    style: TextStyle(
                      color: Colors.white54,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),

            Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: Colors.white38,
            ),
          ],
        ),
      ),
    );
  }

  // ==============================================================
  // ACTIVITY
  // ==============================================================

  Widget _buildActivityCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF0B1928),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Colors.white.withOpacity(0.06),
        ),
      ),
      child: const Column(
        children: [
          _ActivityRow(
            icon: Icons.delete_outline,
            title: 'Waste collected',
            value: '148 kg',
          ),

          Divider(
            color: Colors.white12,
          ),

          _ActivityRow(
            icon: Icons.psychology_outlined,
            title: 'AI classifications',
            value: '326',
          ),

          Divider(
            color: Colors.white12,
          ),

          _ActivityRow(
            icon: Icons.local_shipping_outlined,
            title: 'Completed routes',
            value: '18',
          ),
        ],
      ),
    );
  }

  // ==============================================================
  // STATUS TEXT
  // ==============================================================

  String _statusText() {
    switch (_missionState) {
      case MissionState.idle:
        return 'Robot fleet ready';

      case MissionState.scanning:
        return 'AI scanning medical waste...';

      case MissionState.detected:
        return 'Waste detected • $_detectedWaste';

      case MissionState.moving:
        return 'Robot moving to Ward 03';

      case MissionState.collecting:
        return 'Robot collecting waste';

      case MissionState.segregating:
        return 'Waste segregation in progress';

      case MissionState.completed:
        return 'Mission completed successfully';
    }
  }
}

// ================================================================
// ACTIVITY ROW
// ================================================================

class _ActivityRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _ActivityRow({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Icon(
            icon,
            color: const Color(0xFF00E5FF),
            size: 21,
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 13,
              ),
            ),
          ),

          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

// ================================================================
// HOSPITAL MAP PAINTER
// ================================================================

class HospitalMapPainter extends CustomPainter {
  final MissionState missionState;
  final double animationValue;
  final double pulseValue;

  HospitalMapPainter({
    required this.missionState,
    required this.animationValue,
    required this.pulseValue,
  });

  @override
  void paint(
    Canvas canvas,
    Size size,
  ) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    // ============================================================
    // BACKGROUND GRID
    // ============================================================

    paint.color = Colors.white.withOpacity(0.035);

    for (double x = 0; x < size.width; x += 28) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        paint,
      );
    }

    for (double y = 0; y < size.height; y += 28) {
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        paint,
      );
    }

    // ============================================================
    // HOSPITAL
    // ============================================================

    paint
      ..color = const Color(0xFF00E5FF).withOpacity(0.2)
      ..style = PaintingStyle.fill;

    final hospital = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        25,
        70,
        size.width * 0.48,
        205,
      ),
      const Radius.circular(15),
    );

    canvas.drawRRect(
      hospital,
      paint,
    );

    paint
      ..color = const Color(0xFF00E5FF).withOpacity(0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    canvas.drawRRect(
      hospital,
      paint,
    );

    // ============================================================
    // WARDS
    // ============================================================

    _drawWard(
      canvas,
      Rect.fromLTWH(
        40,
        88,
        105,
        75,
      ),
      'WARD 01',
    );

    _drawWard(
      canvas,
      Rect.fromLTWH(
        157,
        88,
        105,
        75,
      ),
      'WARD 02',
    );

    _drawWard(
      canvas,
      Rect.fromLTWH(
        40,
        180,
        105,
        75,
      ),
      'WARD 03',
    );

    _drawWard(
      canvas,
      Rect.fromLTWH(
        157,
        180,
        105,
        75,
      ),
      'ICU',
    );

    // ============================================================
    // WASTE POINT
    // ============================================================

    final wastePoint = const Offset(
      92,
      215,
    );

    _drawPoint(
      canvas,
      wastePoint,
      Colors.redAccent,
      Icons.warning,
    );

    // ============================================================
// ANIMATED SEGREGATION FACILITY
// ============================================================

final segregationPoint = Offset(
  size.width - 75,
  160,
);

final segregationActive =
    missionState == MissionState.segregating ||
    missionState == MissionState.completed;

// ============================================================
// OUTER GLOW
// ============================================================

final segregationGlow = Paint()
  ..color = Colors.purpleAccent.withOpacity(
    segregationActive
        ? 0.18 + pulseValue * 0.10
        : 0.06,
  )
  ..style = PaintingStyle.fill;

canvas.drawCircle(
  segregationPoint,
  segregationActive
      ? 48 + pulseValue * 5
      : 42,
  segregationGlow,
);

// ============================================================
// MAIN FACILITY
// ============================================================

final facilityPaint = Paint()
  ..color = Colors.purpleAccent.withOpacity(
    segregationActive ? 0.25 : 0.15,
  )
  ..style = PaintingStyle.fill;

canvas.drawCircle(
  segregationPoint,
  38,
  facilityPaint,
);

// ============================================================
// FACILITY BORDER
// ============================================================

final borderPaint = Paint()
  ..color = Colors.purpleAccent.withOpacity(
    segregationActive ? 0.9 : 0.5,
  )
  ..style = PaintingStyle.stroke
  ..strokeWidth = segregationActive ? 2.5 : 1.5;

canvas.drawCircle(
  segregationPoint,
  38,
  borderPaint,
);

// ============================================================
// INNER RING
// ============================================================

if (segregationActive) {
  final innerPaint = Paint()
    ..color = Colors.purpleAccent.withOpacity(0.7)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.5;

  canvas.drawCircle(
    segregationPoint,
    25 + pulseValue * 4,
    innerPaint,
  );
}

// ============================================================
// SORTING CORE
// ============================================================

final corePaint = Paint()
  ..color = segregationActive
      ? Colors.purpleAccent
      : Colors.purpleAccent.withOpacity(0.6)
  ..style = PaintingStyle.fill;

canvas.drawCircle(
  segregationPoint,
  11,
  corePaint,
);

final coreInnerPaint = Paint()
  ..color = const Color(0xFF07111F)
  ..style = PaintingStyle.fill;

canvas.drawCircle(
  segregationPoint,
  6,
  coreInnerPaint,
);

// ============================================================
// SORTING PARTICLES
// ============================================================

if (segregationActive) {
  for (int i = 0; i < 6; i++) {
    final angle =
        (pulseValue * math.pi * 2) +
        (i * math.pi / 3);

    final particlePosition = Offset(
      segregationPoint.dx +
          math.cos(angle) * 30,
      segregationPoint.dy +
          math.sin(angle) * 30,
    );

    final particlePaint = Paint()
      ..color = Colors.purpleAccent.withOpacity(0.75)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(
      particlePosition,
      2.5,
      particlePaint,
    );
  }
}

// ============================================================
// OUTER GLOW
// ============================================================

final glowRoutePaint = Paint()
  ..color = const Color(0xFF00E5FF).withOpacity(0.08)
  ..strokeWidth = 12
  ..style = PaintingStyle.stroke
  ..strokeCap = StrokeCap.round;
final route = Path();
canvas.drawPath(
  route,
  glowRoutePaint,
);

// ============================================================
// MAIN ENERGY ROUTE
// ============================================================

final mainRoutePaint = Paint()
  ..color = const Color(0xFF00E5FF).withOpacity(0.38)
  ..strokeWidth = 3
  ..style = PaintingStyle.stroke
  ..strokeCap = StrokeCap.round;

canvas.drawPath(
  route,
  mainRoutePaint,
);

// ============================================================
// ROUTE DASH EFFECT
// ============================================================

final dashPaint = Paint()
  ..color = const Color(0xFF7CFFFF).withOpacity(0.9)
  ..strokeWidth = 2
  ..style = PaintingStyle.stroke
  ..strokeCap = StrokeCap.round;

const dashLength = 10.0;
const gapLength = 8.0;

void drawDashedLine(
  Offset start,
  Offset end,
) {
  final distance = (end - start).distance;

  final direction =
      (end - start) / distance;

  double current = 0;

  while (current < distance) {
    final startPoint =
        start + direction * current;

    final endDistance =
        math.min(
          current + dashLength,
          distance,
        );

    final endPoint =
        start + direction * endDistance;

    canvas.drawLine(
      startPoint,
      endPoint,
      dashPaint,
    );

    current += dashLength + gapLength;
  }
}

final middlePoint = Offset(
  size.width * 0.55,
  wastePoint.dy,
);

drawDashedLine(
  wastePoint,
  middlePoint,
);

drawDashedLine(
  middlePoint,
  segregationPoint,
);

// ============================================================
// ROUTE FLOW EFFECT
// ============================================================

_drawRouteFlow(
  canvas,
  wastePoint,
  segregationPoint,
  size,
);
// ============================================================
// ROBOT POSITION
// ============================================================

final robotPosition = _calculateRobotPosition(
  wastePoint,
  segregationPoint,
  size,
);

_drawRobot(
  canvas,
  robotPosition,
);

// ============================================================
// LABELS
// ============================================================

_drawText(
  canvas,
  'HOSPITAL',
  const Offset(38, 55),
);

_drawText(
  canvas,
  missionState == MissionState.segregating
      ? 'SORTING...'
      : missionState == MissionState.completed
          ? 'SORTED ✓'
          : 'SEGREGATION',
  Offset(
    size.width - 112,
    112,
  ),
);
_drawText(
  canvas,
  'ROBOT-01',
  Offset(
    robotPosition.dx - 27,
    robotPosition.dy + 24,
  ),
);
    // ============================================================
    // LABELS
    // ============================================================

    _drawText(
      canvas,
      'HOSPITAL',
      const Offset(38, 55),
    );

    _drawText(
      canvas,
      'SEGREGATION',
      Offset(
        size.width - 112,
        112,
      ),
    );

    _drawText(
      canvas,
      'ROBOT-01',
      Offset(
        robotPosition.dx - 27,
        robotPosition.dy + 24,
      ),
    );
  }

  // ==============================================================
  // ROBOT POSITION
  // ==============================================================

  Offset _calculateRobotPosition(
    Offset waste,
    Offset segregation,
    Size size,
  ) {
    // Initial position.
    if (missionState == MissionState.idle ||
        missionState == MissionState.scanning ||
        missionState == MissionState.detected) {
      return const Offset(
        165,
        315,
      );
    }

    // Robot remains at waste while collecting.
    if (missionState == MissionState.collecting) {
      return waste;
    }

    // Robot remains at segregation after arrival.
    if (missionState == MissionState.segregating ||
        missionState == MissionState.completed) {
      return segregation;
    }

    // ============================================================
    // SMOOTH MOVEMENT
    // ==============================================================

    final t = animationValue;

    final start = waste;

    final middle = Offset(
      size.width * 0.55,
      waste.dy,
    );

    final end = segregation;

    if (t < 0.5) {
      return Offset.lerp(
        start,
        middle,
        _easeInOut(t * 2),
      )!;
    }

    return Offset.lerp(
      middle,
      end,
      _easeInOut((t - 0.5) * 2),
    )!;
  }

  // ==============================================================
  // SMOOTH EASING
  // ==============================================================

  double _easeInOut(double value) {
    return value * value * (3 - 2 * value);
  }

  // ==============================================================
// ANIMATED ENERGY FLOW
// ==============================================================

void _drawRouteFlow(
  Canvas canvas,
  Offset waste,
  Offset segregation,
  Size size,
) {
  final middle = Offset(
    size.width * 0.55,
    waste.dy,
  );

  final progress = animationValue;

  Offset point;

  if (progress < 0.5) {
    point = Offset.lerp(
      waste,
      middle,
      progress * 2,
    )!;
  } else {
    point = Offset.lerp(
      middle,
      segregation,
      (progress - 0.5) * 2,
    )!;
  }

  // ============================================================
  // ENERGY GLOW
  // ============================================================

  final glowPaint = Paint()
    ..color = const Color(0xFF00E5FF).withOpacity(0.18)
    ..style = PaintingStyle.fill;

  canvas.drawCircle(
    point,
    13,
    glowPaint,
  );

  // ============================================================
  // MAIN ENERGY CORE
  // ============================================================

  final corePaint = Paint()
    ..color = const Color(0xFF7CFFFF)
    ..style = PaintingStyle.fill;

  canvas.drawCircle(
    point,
    4,
    corePaint,
  );

  // ============================================================
  // SMALL TRAILING PARTICLES
  // ============================================================

  for (int i = 1; i <= 3; i++) {
    final previousProgress =
        (progress - i * 0.025)
            .clamp(0.0, 1.0);

    Offset particle;

    if (previousProgress < 0.5) {
      particle = Offset.lerp(
        waste,
        middle,
        previousProgress * 2,
      )!;
    } else {
      particle = Offset.lerp(
        middle,
        segregation,
        (previousProgress - 0.5) * 2,
      )!;
    }

    final particlePaint = Paint()
      ..color = const Color(0xFF00E5FF)
          .withOpacity(0.5 / i)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(
      particle,
      math.max(1.2, 3.5 - i * 0.7),
      particlePaint,
    );
  }
}
  // ==============================================================
  // WARD
  // ==============================================================

  void _drawWard(
    Canvas canvas,
    Rect rect,
    String label,
  ) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.035)
      ..style = PaintingStyle.fill;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        rect,
        const Radius.circular(8),
      ),
      paint,
    );

    _drawText(
      canvas,
      label,
      Offset(
        rect.left + 10,
        rect.top + 10,
      ),
    );
  }

 // ==============================================================
// SMART WASTE PICKUP POINT
// ==============================================================

void _drawPoint(
  Canvas canvas,
  Offset point,
  Color color,
  IconData icon,
) {
  // Waste disappears after collection starts.
  final collected =
      missionState == MissionState.collecting ||
      missionState == MissionState.segregating ||
      missionState == MissionState.completed;

  if (collected) {
    // Pickup confirmation ring.
    final pickupPaint = Paint()
      ..color = const Color(0xFF00E5FF).withOpacity(0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    canvas.drawCircle(
      point,
      13 + (pulseValue * 5),
      pickupPaint,
    );

    // Small pickup center.
    final centerPaint = Paint()
      ..color = const Color(0xFF00E5FF)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(
      point,
      4,
      centerPaint,
    );

    return;
  }

  // ------------------------------------------------------------
  // NORMAL WASTE PULSE
  // ------------------------------------------------------------

  final pulse = 8 + pulseValue * 10;

  final glowPaint = Paint()
    ..color = color.withOpacity(0.08)
    ..style = PaintingStyle.fill;

  canvas.drawCircle(
    point,
    pulse + 10,
    glowPaint,
  );

  final ringPaint = Paint()
    ..color = color.withOpacity(0.35)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2;

  canvas.drawCircle(
    point,
    pulse,
    ringPaint,
  );

  final wastePaint = Paint()
    ..color = color
    ..style = PaintingStyle.fill;

  canvas.drawCircle(
    point,
    8,
    wastePaint,
  );

  // ------------------------------------------------------------
  // WARNING CORE
  // ------------------------------------------------------------

  final corePaint = Paint()
    ..color = Colors.white
    ..style = PaintingStyle.fill;

  canvas.drawCircle(
    point,
    2.5,
    corePaint,
  );
}

 // ==============================================================
// HIGH-TECH ROBOT
// ==============================================================

void _drawRobot(
  Canvas canvas,
  Offset position,
) {
  // ------------------------------------------------------------
  // OUTER GLOW
  // ------------------------------------------------------------

  final glowPaint = Paint()
    ..color = const Color(0xFF00E5FF).withOpacity(0.10)
    ..style = PaintingStyle.fill;

  canvas.drawCircle(
    position,
    30,
    glowPaint,
  );

  final glowPaint2 = Paint()
    ..color = const Color(0xFF00E5FF).withOpacity(0.08)
    ..style = PaintingStyle.fill;

  canvas.drawCircle(
    position,
    23,
    glowPaint2,
  );

  // ------------------------------------------------------------
  // ROBOT BODY
  // ------------------------------------------------------------

  final bodyPaint = Paint()
    ..color = const Color(0xFF00E5FF)
    ..style = PaintingStyle.fill;

  final bodyRect = RRect.fromRectAndRadius(
    Rect.fromCenter(
      center: position,
      width: 28,
      height: 24,
    ),
    const Radius.circular(7),
  );

  canvas.drawRRect(
    bodyRect,
    bodyPaint,
  );

  // ------------------------------------------------------------
  // ROBOT INNER PANEL
  // ------------------------------------------------------------

  final panelPaint = Paint()
    ..color = const Color(0xFF07111F)
    ..style = PaintingStyle.fill;

  final panelRect = RRect.fromRectAndRadius(
    Rect.fromCenter(
      center: Offset(
        position.dx,
        position.dy - 1,
      ),
      width: 18,
      height: 14,
    ),
    const Radius.circular(4),
  );

  canvas.drawRRect(
    panelRect,
    panelPaint,
  );

  // ------------------------------------------------------------
  // ROBOT EYES
  // ------------------------------------------------------------

  final eyePaint = Paint()
    ..color = Colors.white
    ..style = PaintingStyle.fill;

  canvas.drawCircle(
    Offset(
      position.dx - 5,
      position.dy - 3,
    ),
    2,
    eyePaint,
  );

  canvas.drawCircle(
    Offset(
      position.dx + 5,
      position.dy - 3,
    ),
    2,
    eyePaint,
  );

  // ------------------------------------------------------------
  // ANTENNA
  // ------------------------------------------------------------

  final antennaPaint = Paint()
    ..color = const Color(0xFF00E5FF)
    ..strokeWidth = 2
    ..style = PaintingStyle.stroke;

  canvas.drawLine(
    Offset(
      position.dx,
      position.dy - 12,
    ),
    Offset(
      position.dx,
      position.dy - 19,
    ),
    antennaPaint,
  );

  final antennaLight = Paint()
    ..color = Colors.white
    ..style = PaintingStyle.fill;

  canvas.drawCircle(
    Offset(
      position.dx,
      position.dy - 20,
    ),
    2.5,
    antennaLight,
  );

  // ------------------------------------------------------------
  // LEFT WHEEL
  // ------------------------------------------------------------

  final wheelPaint = Paint()
    ..color = const Color(0xFF172B3D)
    ..style = PaintingStyle.fill;

  canvas.drawCircle(
    Offset(
      position.dx - 10,
      position.dy + 13,
    ),
    5,
    wheelPaint,
  );

  canvas.drawCircle(
    Offset(
      position.dx + 10,
      position.dy + 13,
    ),
    5,
    wheelPaint,
  );

  // ------------------------------------------------------------
  // WHEEL LIGHTS
  // ------------------------------------------------------------

  final wheelLightPaint = Paint()
    ..color = const Color(0xFF00E5FF)
    ..style = PaintingStyle.fill;

  canvas.drawCircle(
    Offset(
      position.dx - 10,
      position.dy + 13,
    ),
    2,
    wheelLightPaint,
  );

  canvas.drawCircle(
    Offset(
      position.dx + 10,
      position.dy + 13,
    ),
    2,
    wheelLightPaint,
  );

  // ------------------------------------------------------------
  // SIDE SENSOR LIGHTS
  // ------------------------------------------------------------

  final sensorPaint = Paint()
    ..color = Colors.greenAccent
    ..style = PaintingStyle.fill;

  canvas.drawCircle(
    Offset(
      position.dx - 16,
      position.dy,
    ),
    2,
    sensorPaint,
  );

  canvas.drawCircle(
    Offset(
      position.dx + 16,
      position.dy,
    ),
    2,
    sensorPaint,
  );
}

  // ==============================================================
  // TEXT
  // ==============================================================

  void _drawText(
    Canvas canvas,
    String text,
    Offset position,
  ) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          color: Colors.white54,
          fontSize: 8,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.7,
        ),
      ),
      textDirection: TextDirection.ltr,
    );

    textPainter.layout();

    textPainter.paint(
      canvas,
      position,
    );
  }

  // ==============================================================
  // REPAINT
  // ==============================================================

  @override
  bool shouldRepaint(
    covariant HospitalMapPainter oldDelegate,
  ) {
    return oldDelegate.missionState != missionState ||
        oldDelegate.animationValue != animationValue ||
        oldDelegate.pulseValue != pulseValue;
  }
}