import '../../features/auth/domain/entities/user.dart';

// holds the current logged-in user for the session
class SessionStore {
  SessionStore._();
  static final instance = SessionStore._();

  User? _user;

  User? get user => _user;

  void setUser(User user) => _user = user;

  void clear() => _user = null;
}
