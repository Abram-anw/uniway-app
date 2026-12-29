import 'package:shared_preferences/shared_preferences.dart';
import '../core/app_constants.dart';

/// خدمة التفضيلات المحلية — تغلف SharedPreferences في مكان واحد.
class PreferencesService {
  Future<bool> getOnboardingComplete() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(AppConstants.prefOnboardingComplete) ?? false;
  }

  Future<void> setOnboardingComplete(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.prefOnboardingComplete, value);
  }

  Future<bool> getNotificationsEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(AppConstants.prefNotificationsEnabled) ?? true;
  }

  Future<void> setNotificationsEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.prefNotificationsEnabled, value);
  }

  Future<bool> getDarkModeEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(AppConstants.prefDarkModeEnabled) ?? false;
  }

  Future<void> setDarkModeEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.prefDarkModeEnabled, value);
  }

  Future<String?> getRememberedStudentId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConstants.prefRememberedStudentId);
  }

  Future<void> setRememberedStudentId(String? studentId) async {
    final prefs = await SharedPreferences.getInstance();
    if (studentId == null || studentId.isEmpty) {
      await prefs.remove(AppConstants.prefRememberedStudentId);
    } else {
      await prefs.setString(AppConstants.prefRememberedStudentId, studentId);
    }
  }

  Future<Set<String>?> getSubscribedReminderIds() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(AppConstants.prefSubscribedReminders);
    return list?.toSet();
  }

  Future<void> setSubscribedReminderIds(Set<String> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      AppConstants.prefSubscribedReminders,
      ids.toList(),
    );
  }
}
