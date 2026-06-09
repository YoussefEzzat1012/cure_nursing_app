import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:uuid/uuid.dart';
import '../models/user_model.dart';



const _storage = FlutterSecureStorage();
const _uuid = Uuid();

const _kUsers = 'registered_users';
const _kToken = 'access_token';

abstract class AuthRemoteDataSource {
  Future<({UserModel user, String token})> login(String email, String password);
  Future<({UserModel user, String token})> register({
    required String name,
    required String email,
    required String password,
    required String phone,
  });
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  static final Map<String, Map<String, String>> _users = {
    'demo@cure.com': {
      'id': 'u-demo',
      'name': 'Ahmed Hassan',
      'phone': '01012345678',
      'password': 'demo1234',
    },
  };

  @override
  Future<({UserModel user, String token})> login(
    String email,
    String password,
  ) async {
    await Future.delayed(const Duration(milliseconds: 700));

    final record = _users[email.toLowerCase()];
    if (record == null || record['password'] != password) {
      throw Exception('Invalid email or password.');
    }

    final token = _uuid.v4();
    await _storage.write(key: _kToken, value: token);

    final user = UserModel(
      id: record['id']!,
      name: record['name']!,
      email: email,
      phone: record['phone']!,
    );
    return (user: user, token: token);
  }

  @override
  Future<({UserModel user, String token})> register({
    required String name,
    required String email,
    required String password,
    required String phone,
  }) async {
    await Future.delayed(const Duration(milliseconds: 800));

    if (_users.containsKey(email.toLowerCase())) {
      throw Exception('An account with this email already exists.');
    }

    final id = 'u-${_uuid.v4().substring(0, 8)}';
    _users[email.toLowerCase()] = {
      'id': id,
      'name': name,
      'phone': phone,
      'password': password,
    };

    final token = _uuid.v4();
    await _storage.write(key: _kToken, value: token);

    final user = UserModel(id: id, name: name, email: email, phone: phone);
    return (user: user, token: token);
  }
}
