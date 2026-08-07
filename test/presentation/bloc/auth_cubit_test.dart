import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:productcatalog/core/error/app_exception.dart';
import 'package:productcatalog/data/models/user_model.dart';
import 'package:productcatalog/domain/repositories/auth_repository.dart';
import 'package:productcatalog/presentation/bloc/auth/auth_cubit.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repository;

  setUp(() {
    repository = MockAuthRepository();
  });

  const user = UserModel(
    id: 1,
    username: 'emilys',
    email: 'emily.johnson@x.dummyjson.com',
    firstName: 'Emily',
    lastName: 'Johnson',
    image: 'https://dummyjson.com/icon/emilys/128',
    accessToken: 'token',
  );

  group('AuthCubit', () {
    blocTest<AuthCubit, AuthState>(
      'emits [loading, authenticated] when login succeeds',
      setUp: () {
        when(() => repository.login(username: any(named: 'username'), password: any(named: 'password')))
            .thenAnswer((_) async => user);
      },
      build: () => AuthCubit(repository),
      act: (cubit) => cubit.login(username: 'emilys', password: 'emilyspass'),
      expect: () => [const AuthLoading(), const AuthAuthenticated(user)],
    );

    blocTest<AuthCubit, AuthState>(
      'emits [loading, error] when login fails',
      setUp: () {
        when(() => repository.login(username: any(named: 'username'), password: any(named: 'password')))
            .thenThrow(const AppException('Invalid credentials'));
      },
      build: () => AuthCubit(repository),
      act: (cubit) => cubit.login(username: 'wrong', password: 'wrong'),
      expect: () => [const AuthLoading(), const AuthError('Invalid credentials')],
    );

    blocTest<AuthCubit, AuthState>(
      'logout resets state to unauthenticated',
      seed: () => const AuthAuthenticated(user),
      build: () => AuthCubit(repository),
      act: (cubit) => cubit.logout(),
      expect: () => [const AuthUnauthenticated()],
    );
  });
}
