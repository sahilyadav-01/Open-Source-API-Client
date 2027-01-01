import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../core/api/api_client.dart';

class AuthRepository {
  final FlutterSecureStorage _secureStorage;
  final ApiClient _apiClient;
  static const String _tokenKey = 'github_token';

  AuthRepository({
    required FlutterSecureStorage secureStorage,
    required ApiClient apiClient,
  })  : _secureStorage = secureStorage,
        _apiClient = apiClient;

  Future<void> saveToken(String token) async {
    await _secureStorage.write(key: _tokenKey, value: token);
  }

  Future<String?> getToken() async {
    return await _secureStorage.read(key: _tokenKey);
  }

  Future<void> deleteToken() async {
    await _secureStorage.delete(key: _tokenKey);
  }

  Future<void> deleteUsername() async {
    await _secureStorage.delete(key: 'github_username');
  }

  Future<bool> isAuthenticated() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  Future<bool> validateToken(String token) async {
    final trimmedToken = token.trim();
    if (trimmedToken.isEmpty) {
      await deleteToken();
      await deleteUsername();
      return false;
    }

    // Check if the token is valid by making a request to the user endpoint
    try {
      // Temporarily write the token to storage so the interceptor can use it
      await saveToken(trimmedToken);
      final response = await _apiClient.get('/user');
      if (response is Map<String, dynamic> && response['login'] is String) {
        await _secureStorage.write(key: 'github_username', value: response['login'] as String);
        return true;
      }
      // Clean up the temporarily saved token when response is malformed/missing login
      await deleteToken();
      await deleteUsername();
      return false;
    } catch (e) {
      await deleteToken();
      await deleteUsername();
      return false;
    }
  }

  Future<String?> getAuthenticatedUsername() async {
    return await _secureStorage.read(key: 'github_username');
  }
}
