import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Keychain storage utility for Flutter
/// Securely stores sensitive data (like Auth Token) instead of plain text UserDefaults
class KeychainHelper {
  static final KeychainHelper shared = KeychainHelper();

  final FlutterSecureStorage _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

  KeychainHelper();

  // MARK: - Save

  Future<void> set(String value, String key) async {
    await _storage.write(key: key, value: value);
  }

  // MARK: - Read

  Future<String?> get(String key) async {
    return await _storage.read(key: key);
  }

  // MARK: - Delete

  Future<void> delete(String key) async {
    await _storage.delete(key: key);
  }

  // MARK: - Delete All

  Future<void> deleteAll() async {
    await _storage.deleteAll();
  }
}
