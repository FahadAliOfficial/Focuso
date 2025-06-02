import 'package:flutter/material.dart';
import '../services/screen_time_service.dart';

class SettingsScreen extends StatefulWidget {
  final VoidCallback? onSettingsChanged;
  
  const SettingsScreen({super.key, this.onSettingsChanged});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final ScreenTimeService _screenTimeService = ScreenTimeService();
  Duration _dailyLimit = const Duration(hours: 2);
  bool _notificationsEnabled = true;
  bool _breakReminders = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  void _loadSettings() async {
    final dailyLimit = await _screenTimeService.getDailyLimitAsync();
    setState(() {
      _dailyLimit = dailyLimit;
      _notificationsEnabled = _screenTimeService.getNotificationsEnabled();
      _breakReminders = _screenTimeService.getBreakReminders();
    });
  }

  void _showTimePicker() {
    int hours = _dailyLimit.inHours;
    int minutes = _dailyLimit.inMinutes % 60;
    
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Set Daily Limit'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Select your daily screen time limit:',
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 20),
              
              // Hours selector
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Hours: ', style: TextStyle(fontSize: 16)),
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          onPressed: hours > 0 ? () => setState(() => hours--) : null,
                          icon: const Icon(Icons.remove),
                        ),
                        Container(
                          width: 40,
                          alignment: Alignment.center,
                          child: Text(
                            '$hours',
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                        ),
                        IconButton(
                          onPressed: hours < 12 ? () => setState(() => hours++) : null,
                          icon: const Icon(Icons.add),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              
              // Minutes selector
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Minutes: ', style: TextStyle(fontSize: 16)),
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          onPressed: minutes > 0 ? () => setState(() => minutes = (minutes - 1).clamp(0, 59)) : null,
                          icon: const Icon(Icons.remove),
                        ),
                        Container(
                          width: 40,
                          alignment: Alignment.center,
                          child: Text(
                            '$minutes',
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                        ),
                        IconButton(
                          onPressed: minutes < 59 ? () => setState(() => minutes = (minutes + 1).clamp(0, 59)) : null,
                          icon: const Icon(Icons.add),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Quick minute buttons for faster selection
                  Wrap(
                    spacing: 4,
                    children: [
                      _buildQuickMinuteButton(0, () => setState(() => minutes = 0)),
                      _buildQuickMinuteButton(15, () => setState(() => minutes = 15)),
                      _buildQuickMinuteButton(30, () => setState(() => minutes = 30)),
                      _buildQuickMinuteButton(45, () => setState(() => minutes = 45)),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              
              // Current selection display
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Selected: ${_formatDuration(Duration(hours: hours, minutes: minutes))}',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.blue.shade700,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              
              // Quick presets
              const Text('Quick presets:', style: TextStyle(fontSize: 14, color: Colors.grey)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  _buildPresetChip('30 min', const Duration(minutes: 30), () {
                    setState(() {
                      hours = 0;
                      minutes = 30;
                    });
                  }),
                  _buildPresetChip('1 hour', const Duration(hours: 1), () {
                    setState(() {
                      hours = 1;
                      minutes = 0;
                    });
                  }),
                  _buildPresetChip('2 hours', const Duration(hours: 2), () {
                    setState(() {
                      hours = 2;
                      minutes = 0;
                    });
                  }),
                  _buildPresetChip('3 hours', const Duration(hours: 3), () {
                    setState(() {
                      hours = 3;
                      minutes = 0;
                    });
                  }),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                _setDailyLimit(Duration(hours: hours, minutes: minutes));
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPresetChip(String label, Duration duration, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Chip(
        label: Text(label, style: const TextStyle(fontSize: 12)),
        backgroundColor: Colors.grey.shade200,
      ),
    );
  }

  Widget _buildQuickMinuteButton(int minutes, VoidCallback onPressed) {
    return Container(
      width: 32,
      height: 32,
      margin: const EdgeInsets.symmetric(horizontal: 2),
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          padding: EdgeInsets.zero,
          backgroundColor: Colors.blue.withOpacity(0.1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(6),
          ),
        ),
        child: Text(
          '$minutes',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: Colors.blue.shade700,
          ),
        ),
      ),
    );
  }

  void _setDailyLimit(Duration limit) {
    setState(() {
      _dailyLimit = limit;
    });
    _screenTimeService.setDailyLimit(limit);
    Navigator.of(context).pop();
    
    // Notify parent that settings have changed
    if (widget.onSettingsChanged != null) {
      widget.onSettingsChanged!();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // Time Limit Section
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
                child: Column(
                  children: [
                    ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.blue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.timer, color: Colors.blue),
                      ),
                      title: const Text(
                        'Daily Time Limit',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        _formatDuration(_dailyLimit),
                        style: TextStyle(
                          color: Colors.blue.shade600,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      trailing: const Icon(Icons.chevron_right, color: Colors.grey),
                      onTap: _showTimePicker,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              
              // Notifications Section
              Container(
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
                child: Column(
                  children: [
                    SwitchListTile(
                      secondary: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.orange.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.notifications, color: Colors.orange),
                      ),
                      title: const Text(
                        'Notifications',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: const Text('Receive alerts when time limit is reached'),
                      value: _notificationsEnabled,
                      activeColor: Colors.orange,
                      onChanged: (value) {
                        setState(() {
                          _notificationsEnabled = value;
                        });
                        _screenTimeService.setNotificationsEnabled(value);
                        
                        // Notify parent that settings have changed
                        if (widget.onSettingsChanged != null) {
                          widget.onSettingsChanged!();
                        }
                      },
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      secondary: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.green.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.coffee, color: Colors.green),
                      ),
                      title: const Text(
                        'Break Reminders',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: const Text('Remind to take breaks every 30 minutes'),
                      value: _breakReminders,
                      activeColor: Colors.green,
                      onChanged: (value) {
                        setState(() {
                          _breakReminders = value;
                        });
                        _screenTimeService.setBreakReminders(value);
                        
                        // Notify parent that settings have changed
                        if (widget.onSettingsChanged != null) {
                          widget.onSettingsChanged!();
                        }
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              
              // About Section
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
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.purple.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.info_outline, color: Colors.purple),
                        ),
                        const SizedBox(width: 12),
                        const Text(
                          'About',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'This app helps you monitor your screen time usage and develop healthy digital habits. Set daily limits, receive notifications, and track your progress over time.',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('Clear All Data'),
                              content: const Text(
                                'This will permanently delete all your usage data and reset all settings. This action cannot be undone.',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.of(context).pop(),
                                  child: const Text('Cancel'),
                                ),
                                ElevatedButton(
                                  onPressed: () {
                                    _screenTimeService.clearAllData();
                                    Navigator.of(context).pop();
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('All data cleared successfully'),
                                        backgroundColor: Colors.green,
                                      ),
                                    );
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red,
                                    foregroundColor: Colors.white,
                                  ),
                                  child: const Text('Clear'),
                                ),
                              ],
                            ),
                          );
                        },
                        icon: const Icon(Icons.delete_sweep),
                        label: const Text('Clear All Data'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red.shade50,
                          foregroundColor: Colors.red,
                          elevation: 0,
                        ),
                      ),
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

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    }
    return '${minutes}m';
  }
}
