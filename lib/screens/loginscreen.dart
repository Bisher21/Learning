import 'package:flutter/material.dart';
import '../sqldb.dart';
import '../screens/TeacherHomeScreen.dart';
import 'Units_screen.dart';

class LoginRegisterScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return LoginScreen();
  }
}

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  String _selectedRole = 'student';

 

  Future<void> _login() async {
    String u = _usernameController.text.trim();
    String p = _passwordController.text.trim();

    if (u.isEmpty || p.isEmpty) {
      _showError('Please fill in all fields');
      return;
    }

    final result = await _validateUser(u, p);
    if (result != 'Login successful') {
      _showError(result);
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder:
            (_) =>
                _selectedRole == 'teacher'
                    ? TeacherHomeScreen()
                    : UnitsScreen(studentEmail: u),
      ),
    );
  }

  Future<String> _validateUser(String u, String p) async {
    final db = await SqlDb().db;
    if (db == null) return 'Database error';
    String table = _selectedRole == 'teacher' ? 'teachers' : 'students';
    var user = await db.query(
      table,
      where: 'username = ? AND password = ?',
      whereArgs: [u, p],
    );
    return user.isNotEmpty ? 'Login successful' : 'Invalid credentials';
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
  }

  Widget _buildTextField(
    TextEditingController controller,
    String hintText,
    bool isPassword,
  ) {
    return TextField(
      controller: controller,
      obscureText: isPassword,
      style: TextStyle(fontFamily: 'Poppins'),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(fontFamily: 'Poppins'),
        filled: true,
        fillColor: Colors.white.withOpacity(0.9),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

 Widget _buildDropdown() {
  return Center(
    child: Container(
      width: 300, 
      child: DropdownButtonFormField<String>(
        value: _selectedRole,
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
        items: [
          DropdownMenuItem(
            value: 'student',
            child: Text('Student', style: TextStyle(fontFamily: 'Poppins')),
          ),
          DropdownMenuItem(
            value: 'teacher',
            child: Text('Teacher', style: TextStyle(fontFamily: 'Poppins')),
          ),
        ],
        onChanged: (val) => setState(() => _selectedRole = val!),
        dropdownColor: Colors.white,
      ),
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset('assets/images/geometry.jpg', fit: BoxFit.cover),
          ),
          Container(color: Colors.black.withOpacity(0.3)),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Icon(Icons.person, size: 100, color: Colors.white),
                  const SizedBox(height: 20),
                  _buildDropdown(),
                  const SizedBox(height: 20),
                  _buildTextField(
                    _usernameController,
                    'Enter your email',
                    false,
                  ),
                  const SizedBox(height: 20),
                  _buildTextField(
                    _passwordController,
                    'Enter your password',
                    true,
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _login,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(
                        horizontal: 40,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    child: Text(
                      'Login',
                      style: TextStyle(
                        color: Colors.deepPurple,
                        fontSize: 16,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed:
                        () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => RegisterScreen()),
                        ),
                    child: Text(
                      "Don't have an account? Create one",
                      style: TextStyle(
                        color: Colors.white,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ),
                 
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class RegisterScreen extends StatefulWidget {
  @override
  _RegisterScreenState createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  String _selectedRole = 'student';

  Future<void> _register() async {
    String u = _usernameController.text.trim();
    String p = _passwordController.text.trim();

    if (u.isEmpty || p.isEmpty) {
      _showError('Please fill in all fields');
      return;
    }

    final parts = u.split('@');
    if (parts.length != 2 || !['gmail.com', 'yahoo.com'].contains(parts[1])) {
      _showError('Invalid email domain');
      return;
    }

    final db = await SqlDb().db;
    String table = _selectedRole == 'teacher' ? 'teachers' : 'students';
    var exists = await db!.query(table, where: 'username = ?', whereArgs: [u]);

    if (exists.isNotEmpty) {
      _showError('Email already exists');
      return;
    }

    await db.insert(table, {'username': u, 'password': p});

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder:
            (_) =>
                _selectedRole == 'teacher'
                    ? TeacherHomeScreen()
                    : UnitsScreen(studentEmail: u),
      ),
    );
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
  }

  Widget _buildTextField(
    TextEditingController controller,
    String hintText,
    bool isPassword,
  ) {
    return TextField(
      controller: controller,
      obscureText: isPassword,
      style: TextStyle(fontFamily: 'Poppins'),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(fontFamily: 'Poppins'),
        filled: true,
        fillColor: Colors.white.withOpacity(0.9),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

 Widget _buildDropdown() {
  return Center(
    child: Container(
      width: 300,      
      child: DropdownButtonFormField<String>(
        value: _selectedRole,
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
        items: [
          DropdownMenuItem(
            value: 'student',
            child: Text('Student', style: TextStyle(fontFamily: 'Poppins')),
          ),
          DropdownMenuItem(
            value: 'teacher',
            child: Text('Teacher', style: TextStyle(fontFamily: 'Poppins')),
          ),
        ],
        onChanged: (val) => setState(() => _selectedRole = val!),
        dropdownColor: Colors.white,
      ),
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset('assets/images/geometry.jpg', fit: BoxFit.cover),
          ),
          Container(color: Colors.black.withOpacity(0.3)),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Icon(Icons.app_registration, size: 100, color: Colors.white),
                  const SizedBox(height: 20),
                  _buildDropdown(),
                  const SizedBox(height: 20),
                  _buildTextField(
                    _usernameController,
                    'Enter your email',
                    false,
                  ),
                  const SizedBox(height: 20),
                  _buildTextField(
                    _passwordController,
                    'Enter your password',
                    true,
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _register,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(
                        horizontal: 40,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    child: Text(
                      'Register',
                      style: TextStyle(
                        color: Colors.deepPurple,
                        fontSize: 16,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(
                      'Back to login',
                      style: TextStyle(
                        color: Colors.white,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
