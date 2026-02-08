import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:convert';

class LocalStorage {
  // Singleton instance
  static final LocalStorage sharedInstance = LocalStorage._internal();

  factory LocalStorage() => sharedInstance;

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  LocalStorage._internal();

  /// Save Map<String, dynamic> as JSON string
  Future<void> setUserRef({required String key, required Map<String, dynamic> value}) async {
    final jsonString = jsonEncode(value);
    await _storage.write(key: key, value: jsonString);
  }

  /// Read Map<String, dynamic> from JSON string
  Future<Map<String, dynamic>?> getUserRef({required String key}) async {
    final jsonString = await _storage.read(key: key);
    if (jsonString == null) return null;
    return jsonDecode(jsonString) as Map<String, dynamic>;
  }

  /// Save auth status (as string)
  Future<void> setAuthStatus({required String key, required String value}) async {
    await _storage.write(key: key, value: value);
  }

  /// Read auth status
  Future<String?> getAuthStatus({required String key}) async {
    return await _storage.read(key: key);
  }

  /// Delete a key
  Future<void> deleteValue(String key) async {
    await _storage.delete(key: key);
  }

  /// Delete everything
  Future<void> deleteAll() async {
    await _storage.deleteAll();
  }
}
