import 'package:shared_preferences/shared_preferences.dart';

class ScreenTimeService {
  static const String _dailyLimitKey = 'daily_limit';
  static const String _todayUsageKey = 'today_usage';
  static const String _notificationsKey = 'notifications_enabled';
  static const String _breakRemindersKey = 'break_reminders';
  static const String _timerActiveKey = 'timer_active';
  static const String _lastResetDateKey = 'last_reset_date';

  Future<SharedPreferences> get _prefs async => await SharedPreferences.getInstance();

  Duration? _cachedDailyLimit;

  // Initialize the service and load cached values
  Future<void> initialize() async {
    await getDailyLimitAsync();
  }

  Duration getDailyLimit() {
    // Return cached value or default if not loaded yet
    return _cachedDailyLimit ?? const Duration(hours: 2);
  }

  Future<Duration> getDailyLimitAsync() async {
    final prefs = await _prefs;
    final minutes = prefs.getInt(_dailyLimitKey) ?? 120; // Default 2 hours
    _cachedDailyLimit = Duration(minutes: minutes);
    return _cachedDailyLimit!;
  }

  Future<void> setDailyLimit(Duration limit) async {
    final prefs = await _prefs;
    await prefs.setInt(_dailyLimitKey, limit.inMinutes);
    // Update the cache immediately
    _cachedDailyLimit = limit;
  }

  Duration getTodayUsage() {
    // Simulate some usage for demo
    return const Duration(minutes: 0);
  }

  Future<void> updateUsage(Duration usage) async {
    final prefs = await _prefs;
    await prefs.setInt(_todayUsageKey, usage.inMinutes);
  }

  List<Duration> getWeeklyUsage() {
    // Simulate weekly data for demo
    return [
      const Duration(hours: 2, minutes: 30), // Monday
      const Duration(hours: 1, minutes: 45), // Tuesday
      const Duration(hours: 3, minutes: 15), // Wednesday
      const Duration(hours: 2, minutes: 0),  // Thursday
      const Duration(hours: 1, minutes: 30), // Friday
      const Duration(hours: 4, minutes: 0),  // Saturday
      const Duration(hours: 2, minutes: 45), // Sunday
    ];
  }

  bool getNotificationsEnabled() {
    return true; // Default enabled
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    final prefs = await _prefs;
    await prefs.setBool(_notificationsKey, enabled);
  }

  bool getBreakReminders() {
    return true; // Default enabled
  }

  Future<void> setBreakReminders(bool enabled) async {
    final prefs = await _prefs;
    await prefs.setBool(_breakRemindersKey, enabled);
  }

  bool isTimerActive() {
    return false; // Default inactive
  }

  Future<void> setTimerActive(bool active) async {
    final prefs = await _prefs;
    await prefs.setBool(_timerActiveKey, active);
  }

  Future<void> resetDailyUsage() async {
    final prefs = await _prefs;
    await prefs.setInt(_todayUsageKey, 0);
    await prefs.setString(_lastResetDateKey, DateTime.now().toIso8601String());
  }

  Future<void> clearAllData() async {
    final prefs = await _prefs;
    await prefs.clear();
  }
}
