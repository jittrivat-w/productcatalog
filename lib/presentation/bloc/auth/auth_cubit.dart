import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/app_exception.dart';
import '../../../data/models/user_model.dart';
import '../../../domain/repositories/auth_repository.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._repository) : super(const AuthUnauthenticated());

  final AuthRepository _repository;

  Future<void> login({required String username, required String password}) async {
    emit(const AuthLoading());
    try {
      final user = await _repository.login(username: username, password: password);
      emit(AuthAuthenticated(user));
    } on AppException catch (e) {
      emit(AuthError(e.message));
    } catch (e) {
      emit(AuthError('เกิดข้อผิดพลาดที่ไม่คาดคิด: $e'));
    }
  }

  void logout() => emit(const AuthUnauthenticated());
}
