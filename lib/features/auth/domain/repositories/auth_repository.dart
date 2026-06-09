import '../entities/user.dart';
import '../../../../core/error/failures.dart';

abstract class AuthRepository {
  Future<({User user, String token})> login(String email, String password);
  Future<({User user, String token})> register({
    required String name,
    required String email,
    required String password,
    required String phone,
  });
  Future<void> logout();
}
