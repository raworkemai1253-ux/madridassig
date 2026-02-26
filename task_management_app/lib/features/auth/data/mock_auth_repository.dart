import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../../../core/error/app_error.dart';
import '../domain/auth_repository.dart';
import '../domain/user_model.dart';
import '../../../core/services/token_storage.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return MockAuthRepository(ref.watch(tokenStorageProvider));
});

class MockAuthRepository implements AuthRepository {
  final TokenStorage _tokenStorage;
  static const _usersKey = 'mock_users';

  MockAuthRepository(this._tokenStorage);

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  @override
  Future<UserModel> login(String email, String password) async {
    await Future.delayed(const Duration(seconds: 1)); // Simulate network
    final prefs = await _prefs;
    final usersJson = prefs.getStringList(_usersKey) ?? [];

    for (var userStr in usersJson) {
      final userMap = jsonDecode(userStr);
      if (userMap['email'] == email && userMap['password'] == password) {
        final token = const Uuid().v4(); // Generate mock token
        final user = UserModel(
          id: userMap['id'],
          email: userMap['email'],
          token: token,
          name: userMap['name'],
        );
        await _tokenStorage.saveToken(token);
        return user;
      }
    }
    throw AppError('Invalid email or password', code: 'AUTH_WRONG_CREDENTIALS');
  }

  @override
  Future<UserModel> register(String name, String email, String password) async {
    await Future.delayed(const Duration(seconds: 1)); // Simulate network
    final prefs = await _prefs;
    final usersJson = prefs.getStringList(_usersKey) ?? [];

    // Check if email exists
    for (var userStr in usersJson) {
      final userMap = jsonDecode(userStr);
      if (userMap['email'] == email) {
        throw AppError('Email already in use', code: 'AUTH_EMAIL_EXISTS');
      }
    }

    final id = const Uuid().v4();
    final userMap = {
      'id': id,
      'name': name,
      'email': email,
      'password': password,
    };

    usersJson.add(jsonEncode(userMap));
    await prefs.setStringList(_usersKey, usersJson);

    final token = const Uuid().v4();
    await _tokenStorage.saveToken(token);
    return UserModel(id: id, email: email, token: token, name: name);
  }

  @override
  Future<void> logout() async {
    await Future.delayed(const Duration(milliseconds: 500));
    await _tokenStorage.deleteToken();
  }
}
