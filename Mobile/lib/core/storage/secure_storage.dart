import 'dart:html' as html;
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorage {
  static const _storage = FlutterSecureStorage();
  static const _tokenKey = 'access_token';
  static const _deviceIdKey = 'device_id';
  static const _lastFcmTokenKey = 'last_fcm_token';

  static Future<void> saveToken(String token) async {
    if (kIsWeb) {
      html.window.localStorage[_tokenKey] = token;
    } else {
      await _storage.write(key: _tokenKey, value: token);
    }
  }

  static Future<String?> getToken() async {
    if (kIsWeb) {
      return html.window.localStorage[_tokenKey];
    }
    return await _storage.read(key: _tokenKey);
  }

  static Future<void> deleteToken() async {
    if (kIsWeb) {
      html.window.localStorage.remove(_tokenKey);
    } else {
      await _storage.delete(key: _tokenKey);
    }
  }

  static Future<String> getDeviceId() async {
    String? existingDeviceId;
    if (kIsWeb) {
      existingDeviceId = html.window.localStorage[_deviceIdKey];
    } else {
      existingDeviceId = await _storage.read(key: _deviceIdKey);
    }

    if (existingDeviceId != null && existingDeviceId.isNotEmpty) {
      return existingDeviceId;
    }

    final generatedDeviceId = 'device-${DateTime.now().microsecondsSinceEpoch}';
    if (kIsWeb) {
      html.window.localStorage[_deviceIdKey] = generatedDeviceId;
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
