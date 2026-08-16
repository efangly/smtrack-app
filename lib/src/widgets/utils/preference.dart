import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:temp_noti/src/services/firebase_api.dart';

/// Configuration storage service for managing app preferences
/// Uses SharedPreferences for persistent local storage
class ConfigStorage {
  // Singleton pattern with cached SharedPreferences instance
  static SharedPreferences? _prefs;
  final FirebaseApi _firebase = FirebaseApi();

  // Storage keys as constants to prevent typos
  static const String _keyAccessToken = 'access_token';
  static const String _keyRefreshToken = 'refresh_token';
  static const String _keyTopic = 'topic';
  static const String _keyDoorTopic = 'door_topic';
  static const String _keyLegacyTopic = 'legacy_topic';
  static const String _keyUserId = 'userId';
  static const String _keyRole = 'role';
  static const String _keyNotification = 'notification';
  static const String _keyDoorNotification = 'door_notification';
  static const String _keyLegacyNotification = 'legacy_notification';

  /// Get SharedPreferences instance (cached)
  Future<SharedPreferences> get _preferences async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  // ============ Token Management ============

  Future<void> saveTokens(String accessToken, String refreshToken) async {
    final prefs = await _preferences;
    await Future.wait([
      prefs.setString(_keyAccessToken, accessToken),
      prefs.setString(_keyRefreshToken, refreshToken),
    ]);
  }

  Future<String?> getAccessToken() async {
    final prefs = await _preferences;
    return prefs.getString(_keyAccessToken);
  }

  Future<String?> getRefreshToken() async {
    final prefs = await _preferences;
    return prefs.getString(_keyRefreshToken);
  }

  // ============ Topic Management ============

  Future<void> saveTopic(String topic, String doorTopic) async {
    final prefs = await _preferences;
    await Future.wait([
      prefs.setString(_keyTopic, topic),
      prefs.setString(_keyDoorTopic, doorTopic),
    ]);
  }

  Future<void> saveLegacyTopic(String topic) async {
    final prefs = await _preferences;
    await prefs.setString(_keyLegacyTopic, topic);
  }

  Future<String?> getTopic() async {
    final prefs = await _preferences;
    return prefs.getString(_keyTopic);
  }

  Future<String?> getDoorTopic() async {
    final prefs = await _preferences;
    return prefs.getString(_keyDoorTopic);
  }

  Future<String?> getLegacyTopic() async {
    final prefs = await _preferences;
    return prefs.getString(_keyLegacyTopic);
  }

  // ============ User Management ============

  Future<void> saveUser(String userId, String role) async {
    final prefs = await _preferences;
    await Future.wait([
      prefs.setString(_keyUserId, userId),
      prefs.setString(_keyRole, role),
    ]);
  }

  Future<String?> getUserId() async {
    final prefs = await _preferences;
    return prefs.getString(_keyUserId);
  }

  Future<String?> getRole() async {
    final prefs = await _preferences;
    return prefs.getString(_keyRole);
  }

  // ============ Notification Management ============

  Future<bool> setNotification(bool status) async {
    return _setNotificationStatus(
      statusKey: _keyNotification,
      topicGetter: getTopic,
      status: status,
    );
  }

  Future<bool> setDoorNotification(bool status) async {
    return _setNotificationStatus(
      statusKey: _keyDoorNotification,
      topicGetter: getDoorTopic,
      status: status,
    );
  }

  Future<bool> setLegacyNotification(bool status) async {
    return _setNotificationStatus(
      statusKey: _keyLegacyNotification,
      topicGetter: getLegacyTopic,
      status: status,
    );
  }

  /// Generic notification status setter to reduce code duplication
  Future<bool> _setNotificationStatus({
    required String statusKey,
    required Future<String?> Function() topicGetter,
    required bool status,
  }) async {
    final prefs = await _preferences;
    try {
      final topic = await topicGetter();
      if (topic == null) return false;

      if (status) {
        await _firebase.subscribeTopic(topic);
      } else {
        await _firebase.unSubscribeTopic(topic);
      }
      await prefs.setBool(statusKey, status);
      return status;
    } on Exception catch (e) {
      if (kDebugMode) print('Notification status error: $e');
      return false;
    }
  }

  Future<bool> getNotification() async {
    final prefs = await _preferences;
    return prefs.getBool(_keyNotification) ?? false;
  }

  Future<bool> getDoorNotification() async {
    final prefs = await _preferences;
    return prefs.getBool(_keyDoorNotification) ?? false;
  }

  Future<bool?> getNotificationStatus() async {
    final prefs = await _preferences;
    return prefs.getBool(_keyNotification);
  }

  Future<bool?> getDoorStatus() async {
    final prefs = await _preferences;
    return prefs.getBool(_keyDoorNotification);
  }

  Future<bool?> getLegacyStatus() async {
    final prefs = await _preferences;
    return prefs.getBool(_keyLegacyNotification);
  }

  // ============ Clear Data ============

  Future<void> clearTokens() async {
    // Unsubscribe from all notifications before clearing
    await Future.wait([
      setNotification(false),
      setDoorNotification(false),
      setLegacyNotification(false),
    ]);

    final prefs = await _preferences;
    await prefs.clear();
    _prefs = null; // Reset cached instance
  }
}
