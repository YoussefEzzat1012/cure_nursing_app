import '../entities/user.dart';
import '../repositories/auth_repository.dart';

class RegisterUseCase {
  final AuthRepository _repo;
  RegisterUseCase(this._repo);

  Future<({User user, String token})> call({
    required String name,
    required String email,
    required String password,
    required String phone,
  }) {
    return _repo.register(
      name: name,
      email: email,
      password: password,
      phone: phone,
    );
  }
}
