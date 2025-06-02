import 'package:flutter/material.dart';
import 'dart:async';
import '../services/screen_time_service.dart';
import '../widgets/circular_timer.dart';
import '../widgets/time_limit_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ScreenTimeService _screenTimeService = ScreenTimeService();
  Timer? _timer;
  Duration _remainingTime = const Duration(hours: 2);
  Duration _dailyLimit = const Duration(hours: 2);
  Duration _usedTime = Duration.zero;
  bool _isActive = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
    _startTimer();
  }

  void _loadSettings() async {
    // Load the daily limit asynchronously to get the latest value
    final dailyLimit = await _screenTimeService.getDailyLimitAsync();
    final usedTime = _screenTimeService.getTodayUsage();
    final isActive = _screenTimeService.isTimerActive();
    
    setState(() {
      _dailyLimit = dailyLimit;
      _usedTime = usedTime;
      _remainingTime = _dailyLimit - _usedTime;
      _isActive = isActive;
    });
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_isActive && _remainingTime.inSeconds > 0) {
        setState(() {
          _remainingTime = _remainingTime - const Duration(seconds: 1);
          _usedTime = _usedTime + const Duration(seconds: 1);
        });
        
        _screenTimeService.updateUsage(_usedTime);
        
        if (_remainingTime.inSeconds <= 0) {
          _showTimeLimitReached();
        }
      }
    });
  }

  void _showTimeLimitReached() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Time Limit Reached'),
        content: const Text(
          'Your daily screen time limit has been reached. Consider taking a break!',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              setState(() {
                _isActive = false;
              });
            },
            child: const Text('OK'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _extendTime();
            },
            child: const Text('Extend 15 min'),
          ),
        ],
      ),
    );
  }

  void _extendTime() {
    setState(() {
      _remainingTime = _remainingTime + const Duration(minutes: 15);
    });
  }

  void _toggleTimer() {
    setState(() {
      _isActive = !_isActive;
    });
    _screenTimeService.setTimerActive(_isActive);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Screen Time Manager'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // Timer section
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: _isActive 
                        ? [Colors.green.shade400, Colors.green.shade600]
                        : [Colors.grey.shade400, Colors.grey.shade600],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(
                      _isActive ? 'Timer Running' : 'Timer Paused',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 20),
                    CircularTimer(
                      remainingTime: _remainingTime,
                      totalTime: _dailyLimit,
                      isActive: _isActive,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Remaining: ${_formatDuration(_remainingTime)}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              
              // Usage summary card
              TimeLimitCard(
                usedTime: _usedTime,
                totalTime: _dailyLimit,
                remainingTime: _remainingTime,
              ),
              const SizedBox(height: 24),
              
              // Control buttons
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 56,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: _isActive 
                              ? [Colors.orange.shade400, Colors.orange.shade600]
                              : [Colors.green.shade400, Colors.green.shade600],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: (_isActive ? Colors.orange : Colors.green).withOpacity(0.3),
                            spreadRadius: 1,
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: ElevatedButton.icon(
                        onPressed: _toggleTimer,
                        icon: Icon(_isActive ? Icons.pause : Icons.play_arrow, size: 24),
                        label: Text(
                          _isActive ? 'Pause Timer' : 'Start Timer',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          foregroundColor: Colors.white,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    height: 56,
                    width: 56,
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.red.shade200),
                    ),
                    child: IconButton(
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Reset Timer'),
                            content: const Text(
                              'This will reset your daily usage timer. Are you sure?',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.of(context).pop(),
                                child: const Text('Cancel'),
                              ),
                              ElevatedButton(
                                onPressed: () {
                                  setState(() {
                                    _remainingTime = _dailyLimit;
                                    _usedTime = Duration.zero;
                                    _isActive = false;
                                  });
                                  _screenTimeService.resetDailyUsage();
                                  Navigator.of(context).pop();
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Timer reset successfully'),
                                      backgroundColor: Colors.green,
                                    ),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                  foregroundColor: Colors.white,
                                ),
                                child: const Text('Reset'),
                              ),
                            ],
                          ),
                        );
                      },
                      icon: Icon(Icons.refresh, color: Colors.red.shade600),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              
              // Quick actions
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.1),
                      spreadRadius: 2,
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Quick Actions',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _buildQuickActionButton(
                            'Extend 15min',
                            Icons.add_circle_outline,
                            Colors.blue,
                            () => _extendTime(),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildQuickActionButton(
                            'Take Break',
                            Icons.coffee,
                            Colors.green,
                            () {
                              setState(() {
                                _isActive = false;
                              });
                              _screenTimeService.setTimerActive(false);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Enjoy your break! ☕'),
                                  backgroundColor: Colors.green,
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActionButton(String label, IconData icon, Color color, VoidCallback onPressed) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: TextButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, color: color, size: 20),
        label: Text(
          label,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
        ),
        style: TextButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    }
    return '${minutes}m';
  }
}
