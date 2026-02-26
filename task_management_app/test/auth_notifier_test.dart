import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_management_app/features/auth/domain/auth_notifier.dart';
import 'package:task_management_app/features/auth/domain/auth_repository.dart';
import 'package:task_management_app/features/auth/domain/auth_state.dart';
import 'package:task_management_app/features/auth/domain/user_model.dart';
import 'package:task_management_app/core/error/app_error.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository mockRepository;

  setUp(() {
    mockRepository = MockAuthRepository();
  });

  ProviderContainer makeProviderContainer(MockAuthRepository repo) {
    final container = ProviderContainer(
      overrides: [authRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('initial state is AuthInitial', () {
    final container = makeProviderContainer(mockRepository);
    expect(container.read(authNotifierProvider), isA<AuthInitial>());
  });

  test('login success updates state to AuthAuthenticated', () async {
    final user = UserModel(
      id: '1',
      email: 'test@test.com',
      token: 'token',
      name: 'Test',
    );
    when(
      () => mockRepository.login('test@test.com', 'password'),
    ).thenAnswer((_) async => user);

    final container = makeProviderContainer(mockRepository);

    // initially AuthInitial
    expect(container.read(authNotifierProvider), isA<AuthInitial>());

    await container
        .read(authNotifierProvider.notifier)
        .login('test@test.com', 'password');

    // after login AuthAuthenticated
    expect(container.read(authNotifierProvider), isA<AuthAuthenticated>());
  });

  test('login failure updates state to AuthError', () async {
    when(
      () => mockRepository.login('wrong@test.com', 'password'),
    ).thenThrow(AppError('Invalid info'));

    final container = makeProviderContainer(mockRepository);

    await container
        .read(authNotifierProvider.notifier)
        .login('wrong@test.com', 'password');

    expect(container.read(authNotifierProvider), isA<AuthError>());
  });
}
