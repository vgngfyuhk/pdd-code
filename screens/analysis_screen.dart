import 'package:flutter/material.dart';
import 'dart:async';
import '../theme/app_theme.dart';
import '../models/patient_case.dart';
import '../services/decision_engine.dart';

class AnalysisScreen extends StatefulWidget {
  final PatientCase patientCase;
  const AnalysisScreen({super.key, required this.patientCase});

  @override
  State<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends State<AnalysisScreen>
    with SingleTickerProviderStateMixin {

  final List<Map<String, dynamic>> _steps = [
    {'label': 'Reading patient data',       'icon': Icons.person_outline},
    {'label': 'Checking pulp vitality',     'icon': Icons.favorite_outline},
    {'label': 'Evaluating infection status','icon': Icons.coronavirus_outlined},
    {'label': 'Analyzing root development', 'icon': Icons.analytics_outlined},
    {'label': 'Reviewing trauma history',   'icon': Icons.warning_amber_outlined},
    {'label': 'Generating recommendation',  'icon': Icons.medical_services_outlined},
  ];

  int _currentStep = 0;
  late AnimationController _pulseCtrl;
  late Animation<double> _pulseAnim;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      duration: const Duration(milliseconds: 900),
      vsync: this,
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.93, end: 1.07).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );

    _timer = Timer.periodic(const Duration(milliseconds: 750), (t) {
      if (_currentStep < _steps.length - 1) {
        setState(() => _currentStep++);
      } else {
        t.cancel();
        // Run the decision engine and navigate
        Future.delayed(const Duration(milliseconds: 500), () {
          if (!mounted) return;
          final result = DecisionEngine.analyze(widget.patientCase);
          widget.patientCase.treatment  = result.treatment;
          widget.patientCase.reasoning  = result.reasoning;
          widget.patientCase.confidence = result.confidence;
          widget.patientCase.keyFactors = result.keyFactors;
          Navigator.pushReplacementNamed(
            context, '/result', arguments: widget.patientCase);
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1A1A1A), Color(0xFF2D2D2D), Color(0xFF444444)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(),

                // ── Pulsing Logo ────────────────────────
                ScaleTransition(
                  scale: _pulseAnim,
                  child: Container(
                    width: 120, height: 120,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withOpacity(0.4), width: 2),
                    ),
                    child: const Icon(Icons.medical_services_rounded,
                      size: 56, color: Colors.white),
                  ),
                ),
                const SizedBox(height: 24),

                const Text('AI Analysis in Progress',
                  style: TextStyle(
                    color: Colors.white, fontSize: 22,
                    fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text(widget.patientCase.patientName,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 14)),
                const SizedBox(height: 36),

                // ── Checklist ───────────────────────────
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.2)),
                  ),
                  child: Column(
                    children: List.generate(_steps.length, (i) {
                      final isDone   = i < _currentStep;
                      final isActive = i == _currentStep;
                      return AnimatedOpacity(
                        opacity: i <= _currentStep ? 1.0 : 0.3,
                        duration: const Duration(milliseconds: 400),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 400),
                              width: 30, height: 30,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isDone
                                  ? Colors.greenAccent.withOpacity(0.8)
                                  : isActive
                                    ? Colors.white.withOpacity(0.25)
                                    : Colors.white.withOpacity(0.1),
                                border: Border.all(
                                  color: isDone
                                    ? Colors.greenAccent
                                    : Colors.white.withOpacity(0.4),
                                  width: 1.5),
                              ),
                              child: Center(
                                child: isDone
                                  ? const Icon(Icons.check,
                                      size: 16, color: Colors.white)
                                  : isActive
                                    ? const SizedBox(
                                        width: 14, height: 14,
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2))
                                    : Icon(
                                        _steps[i]['icon'] as IconData,
                                        size: 14,
                                        color: Colors.white70),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(_steps[i]['label'] as String,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: isActive
                                  ? FontWeight.w600
                                  : FontWeight.normal)),
                            const Spacer(),
                            if (isDone)
                              const Icon(Icons.check_circle_outline,
                                size: 16, color: Colors.greenAccent),
                          ]),
                        ),
                      );
                    }),
                  ),
                ),

                const Spacer(),
                Text('Please wait while AI evaluates this case...',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.7), fontSize: 13)),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }
}