import 'package:core_network/core_network.dart';
import 'package:core_security/core_security.dart';
import 'package:feature_authentication/src/data/authentication_repository.dart';
import 'package:feature_authentication/src/domain/authenticated_user.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final _authenticationRepositoryProvider = Provider<AuthenticationRepository>(
  (ref) => AuthenticationRepository(
    apiClient: ApiClient(baseUrl: 'https://dummyjson.com'),
    tokenStore: SecureTokenStore.platform(),
  ),
);

final authSessionProvider =
    AsyncNotifierProvider<AuthSessionController, AuthenticatedUser?>(
      AuthSessionController.new,
    );

class AuthSessionController extends AsyncNotifier<AuthenticatedUser?> {
  AuthenticationRepository get _repository =>
      ref.read(_authenticationRepositoryProvider);

  @override
  Future<AuthenticatedUser?> build() => _repository.restoreSession();

  Future<bool> login({
    required String username,
    required String password,
  }) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(
      () => _repository.login(username: username, password: password),
    );
    state = result;
    print("hereee $state");
    return result.hasValue && result.value != null;
  }

  Future<void> logout() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await _repository.logout();
      return null;
    });
  }
}
