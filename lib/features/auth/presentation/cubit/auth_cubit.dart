import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/utils/session_store.dart';
import '../../domain/entities/user.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/register_usecase.dart';

abstract class AuthState extends Equatable {
  const AuthState();
  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState { const AuthInitial(); }
class AuthLoading extends AuthState { const AuthLoading(); }

class AuthSuccess extends AuthState {
  final User user;
  const AuthSuccess(this.user);
  @override
  List<Object?> get props => [user];
}

class AuthFailureState extends AuthState {
  final String message;
  const AuthFailureState(this.message);
  @override
  List<Object?> get props => [message];
}

class AuthCubit extends Cubit<AuthState> {
  final LoginUseCase _login;
  final RegisterUseCase _register;

  AuthCubit({required LoginUseCase login, required RegisterUseCase register})
      : _login = login,
        _register = register,
        super(const AuthInitial());

  Future<void> login(String email, String password) async {
    emit(const AuthLoading());
    try {
      final result = await _login(email, password);
      SessionStore.instance.setUser(result.user);
      emit(AuthSuccess(result.user));
    } on Failure catch (f) {
      emit(AuthFailureState(f.message));
    } catch (_) {
      emit(const AuthFailureState('Something went wrong.'));
    }
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String phone,
  }) async {
    emit(const AuthLoading());
    try {
      final result = await _register(name: name, email: email, password: password, phone: phone);
      SessionStore.instance.setUser(result.user);
      emit(AuthSuccess(result.user));
    } on Failure catch (f) {
      emit(AuthFailureState(f.message));
    } catch (_) {
      emit(const AuthFailureState('Something went wrong.'));
    }
  }
}
