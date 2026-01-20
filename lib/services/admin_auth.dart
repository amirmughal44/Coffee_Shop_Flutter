class AdminAuth {
  static const String adminUsername = 'admin';
  static const String adminPassword = 'admin123';
  
  static bool _isAdmin = false;
  
  static bool get isAdmin => _isAdmin;
  
  static bool login(String username, String password) {
    if (username == adminUsername && password == adminPassword) {
      _isAdmin = true;
      return true;
    }
    return false;
  }
  
  static void logout() {
    _isAdmin = false;
  }
}
