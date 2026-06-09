import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remote;
  final _storage = const FlutterSecureStorage();

  AuthRepositoryImpl(this._remote);

  @override
  Future<({User user, String token})> login(String email, String password) async {
    try {
      final result = await _remote.login(email, password);
      return (user: result.user, token: result.token);
    } on Exception catch (e) {
      final msg = e.toString().replaceFirst('Exception: ', '');
      throw ServerFailure(msg);
    }
  }

  @override
  Future<({User user, String token})> register({
    required String name,
    required String email,
    required String password,
    required String phone,
  }) async {
    try {
      final result = await _remote.register(
        name: name,
        email: email,
        password: password,
        phone: phone,
      );
      return (user: result.user, token: result.token);
    } on Exception catch (e) {
      final msg = e.toString().replaceFirst('Exception: ', '');
      throw ServerFailure(msg);
    }
  }

  @override
  Future<void> logout() async => await _storage.deleteAll();
}
