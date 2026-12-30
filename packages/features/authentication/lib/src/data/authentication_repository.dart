import 'package:core_network/core_network.dart';
import 'package:core_security/core_security.dart';
import 'package:feature_authentication/src/domain/authenticated_user.dart';
import 'package:flutter/cupertino.dart';

class AuthenticationException implements Exception {
  const AuthenticationException(this.message);

  final String message;
}

class AuthenticationRepository {
  AuthenticationRepository({
    required ApiClient apiClient,
    required SecureTokenStore tokenStore,
  }) : _apiClient = apiClient,
       _tokenStore = tokenStore;

  final ApiClient _apiClient;
  final SecureTokenStore _tokenStore;
  String? _accessToken;

  Future<AuthenticatedUser> login({
    required String username,
    required String password,
  }) async {
    try {
      final result = await _apiClient.postJson(
        '/auth/login',
        body: {'username': username, 'password': password, 'expiresInMins': 30},
      );
      debugPrint("login resonse $result");
      final user = _parseUser(result);
      await _saveTokens(result);
      return user;
    } on ApiException catch (error) {
      throw _mapApiError(error);
    } on FormatException {
      throw const AuthenticationException(
        'The server returned an invalid account response.',
      );
    }
  }

  Future<AuthenticatedUser?> restoreSession() async {
    final refreshToken = await _tokenStore.readRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) return null;

    try {
      final result = await _apiClient.postJson(
        '/auth/refresh',
        body: {'refreshToken': refreshToken, 'expiresInMins': 30},
      );
      await _saveTokens(result);
      final accessToken = _accessToken;
      if (accessToken == null) {
        throw const AuthenticationException(
          'The server could not restore the session.',
        );
      }
      final user = await _apiClient.getJson(
        '/auth/me',
        bearerToken: accessToken,
      );
      return _parseUser(user);
    } on ApiException catch (error) {
      if (error.statusCode == 401 || error.statusCode == 403) {
        await logout();
        return null;
      }
      throw _mapApiError(error);
    } on FormatException {
      throw const AuthenticationException(
        'The server returned an invalid account response.',
      );
    }
  }

  Future<void> logout() async {
    _accessToken = null;
    await _tokenStore.clear();
  }

  Future<void> _saveTokens(Map<String, Object?> response) async {
    final accessToken = response['accessToken'];
    final refreshToken = response['refreshToken'];
    if (accessToken is! String ||
        accessToken.isEmpty ||
        refreshToken is! String ||
        refreshToken.isEmpty) {
      throw const FormatException('Missing authentication tokens.');
    }
    _accessToken = accessToken;
    await _tokenStore.writeRefreshToken(refreshToken);
  }

  AuthenticatedUser _parseUser(Map<String, Object?> json) {
    final id = json['id'];
    final username = json['username'];
    final email = json['email'];
    final firstName = json['firstName'];
    final lastName = json['lastName'];
    final gender = json['gender'];
    final image = json['image'];
    if (id is! int ||
        username is! String ||
        email is! String ||
        firstName is! String ||
        lastName is! String ||
        gender is! String ||
        image is! String) {
      throw const FormatException('Missing user profile details.');
    }
    return AuthenticatedUser(
      id: id,
      username: username,
      email: email,
      firstName: firstName,
      lastName: lastName,
      gender: gender,
      imageUrl: image,
    );
  }

  AuthenticationException _mapApiError(ApiException error) {
    if (error.isCancellation) {
      return const AuthenticationException('The request was cancelled.');
    }
    if (error.statusCode == 400 || error.statusCode == 401) {
      return const AuthenticationException(
        'Username or password is incorrect.',
      );
    }
    return const AuthenticationException(
      'Unable to connect. Check your connection and try again.',
    );
  }
}
