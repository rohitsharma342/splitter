import '../models/user.dart';
import 'storage_service.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  User? _currentUser;
  String? _token;

  User? get currentUser => _currentUser;
  String? get token => _token;
  bool get isAuthenticated => _currentUser != null && _token != null;

  Future<bool> login(String email, String password) async {
    await Future.delayed(const Duration(seconds: 1));
    
    if (email.isNotEmpty && password.length >= 6) {
      _currentUser = User(
        id: 'user_001',
        name: 'John Doe',
        email: email,
        createdAt: DateTime.now(),
      );
      _token = 'jwt_token_${DateTime.now().millisecondsSinceEpoch}';
      
      await StorageService().saveToken(_token!);
      await StorageService().saveUser(_currentUser!);
      
      return true;
    }
    return false;
  }

  Future<bool> register(String name, String email, String password) async {
    await Future.delayed(const Duration(seconds: 1));
    
    if (name.isNotEmpty && email.isNotEmpty && password.length >= 6) {
      _currentUser = User(
        id: 'user_${DateTime.now().millisecondsSinceEpoch}',
        name: name,
        email: email,
        createdAt: DateTime.now(),
      );
      _token = 'jwt_token_${DateTime.now().millisecondsSinceEpoch}';
      
      await StorageService().saveToken(_token!);
      await StorageService().saveUser(_currentUser!);
      
      return true;
    }
    return false;
  }

  Future<bool> checkAuthStatus() async {
    await Future.delayed(const Duration(milliseconds: 500));
    
    final token = await StorageService().getToken();
    final user = await StorageService().getUser();
    
    if (token != null && user != null) {
      _token = token;
      _currentUser = user;
      return true;
    }
    return false;
  }

  Future<void> logout() async {
    _currentUser = null;
    _token = null;
    await StorageService().clearAll();
  }
}