import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SecureStorage {
  static const _storage = FlutterSecureStorage();
  static const _tokenKey = 'access_token';
  static const _deviceIdKey = 'device_id';
  static const _lastFcmTokenKey = 'last_fcm_token';

  static Future<void> saveToken(String token) async {
    if (kIsWeb) {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_tokenKey, token);
      } catch (e) {
        // Fallback si SharedPreferences falla en web
        print('Warning: SharedPreferences failed, using in-memory storage');
      }
    } else {
      await _storage.write(key: _tokenKey, value: token);
    }
  }

  static Future<String?> getToken() async {
    if (kIsWeb) {
      try {
        final prefs = await SharedPreferences.getInstance();
        return prefs.getString(_tokenKey);
      } catch (e) {
        print('Warning: SharedPreferences failed, returning null');
        return null;
      }
    }
    return await _storage.read(key: _tokenKey);
  }

  static Future<void> deleteToken() async {
    if (kIsWeb) {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove(_tokenKey);
      } catch (e) {
        print('Warning: SharedPreferences failed, ignoring delete');
      }
    } else {
      await _storage.delete(key: _tokenKey);
    }
  }

  static Future<String> getDeviceId() async {
    String? existingDeviceId;
    if (kIsWeb) {
      try {
        final prefs = await SharedPreferences.getInstance();
        existingDeviceId = prefs.getString(_deviceIdKey);
      } catch (e) {
        print('Warning: SharedPreferences failed, generating new device ID');
        existingDeviceId = null;
      }
    } else {
      existingDeviceId = await _storage.read(key: _deviceIdKey);
    }

    if (existingDeviceId != null && existingDeviceId.isNotEmpty) {
      return existingDeviceId;
    }

    final generatedDeviceId = 'device-${DateTime.now().microsecondsSinceEpoch}';
    if (kIsWeb) {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_deviceIdKey, generatedDeviceId);
      } catch (e) {
        print('Warning: SharedPreferences failed, using in-memory device ID');
      }
    } else {
      await _storage.write(key: _deviceIdKey, value: generatedDeviceId);
    }
    return generatedDeviceId;
  }

  static Future<String?> getLastFcmToken() async {
    if (kIsWeb) return null;
    return await _storage.read(key: _lastFcmTokenKey);
  }

  static Future<void> saveLastFcmToken(String token) async {
    if (kIsWeb) return;
    await _storage.write(key: _lastFcmTokenKey, value: token);
  }

  static Future<void> deleteLastFcmToken() async {
    if (kIsWeb) return;
    await _storage.delete(key: _lastFcmTokenKey);
  }
}
