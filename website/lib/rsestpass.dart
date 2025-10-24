import 'package:flutter/material.dart';
import 'main.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ResetPassPage extends StatefulWidget {
  // final String baseUrl;
  final String email;

  const ResetPassPage({Key? key, required this.email}) : super(key: key);
  @override
  _ResetPassPageState createState() => _ResetPassPageState();
}

class _ResetPassPageState extends State<ResetPassPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _offsetAnimation;
  late Animation<double> _scaleAnimation;

  TextEditingController _passwordController = TextEditingController();
  TextEditingController _confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _offsetAnimation = Tween<Offset>(
      begin: Offset(0.0, 0.0),
      end: Offset(0.0, 0.1),
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  /*Future<void> _resetPassword() async {
    String email = 'a'; // You need to get email from previous page
    String password = _passwordController.text.trim();
    String confirmPassword = _confirmPasswordController.text.trim();

    // Call your reset password function here
   // await _resetPassword(email, password, confirmPassword);



  }
  */
  Future<void> _resetPassword() async {
    String email = widget.email;
    String password = _passwordController.text.trim();
    String confirmPassword = _confirmPasswordController.text.trim();

    try {
      if (password != confirmPassword) {
        // Passwords don't match, show an error message
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              backgroundColor: Colors.black.withOpacity(0.3),
              title: Row(
                children: [
                  Icon(
                    Icons.error,
                    color: Colors.red,
                  ),
                  SizedBox(width: 10),
                  Text(
                    'Password Mismatch',
                    style: TextStyle(color: Colors.white),
                  ),
                ],
              ),
              content: Text(
                'The entered passwords do not match.',
                style: TextStyle(color: Colors.white),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: Text('OK',
                      style: TextStyle(color: Color(0xFFFFE797), fontSize: 20)),
                ),
              ],
            );
          },
        );
        return; // Exit the function as passwords don't match
      }

      var url = Uri.parse('http://localhost:3000/users');
      var response = await http.put(
        url,
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        // Password reset successful, navigate to a success page or handle accordingly
        Navigator.push(
          context,
          // MaterialPageRoute(builder: (context) => LoginPage()),
          MaterialPageRoute(builder: (context) => MyApp()),
        );
        print('Password reset successful!');
      } else {
        // Password reset failed, show an error dialog
        print('Password reset failed with status code: ${response.statusCode}');
        print('Response body: ${response.body}');
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              backgroundColor: Colors.black.withOpacity(0.3),
              title: Row(
                children: [
                  Icon(
                    Icons.error,
                    color: Colors.red,
                  ),
                  SizedBox(width: 10),
                  Text(
                    'Password Reset Failed',
                    style: TextStyle(color: Colors.white),
                  ),
                ],
              ),
              content: Text(
                'Password reset failed. Please try again.',
                style: TextStyle(color: Colors.white),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: Text('OK',
                      style: TextStyle(color: Color(0xFFFFE797), fontSize: 20)),
                ),
              ],
            );
          },
        );
      }
    } catch (error) {
      // An error occurred, show an error dialog
      print('Error: $error');
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            backgroundColor: Colors.black.withOpacity(0.3),
            title: Row(
              children: [
                Icon(
                  Icons.error,
                  color: Colors.red,
                ),
                SizedBox(width: 10),
                Text(
                  'Error',
                  style: TextStyle(color: Colors.white),
                ),
              ],
            ),
            content: Text(
              'An error occurred. Please try again later.',
              style: TextStyle(color: Colors.white),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: Text('OK',
                    style: TextStyle(color: Color(0xFFFFE797), fontSize: 20)),
              ),
            ],
          );
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Reset Password', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.blue[800],
        elevation: 0,
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            width: MediaQuery.of(context).size.width *
                0.85, // Card width is 85% of screen width
            child: Card(
              elevation: 10.0,
              shadowColor: Colors.blue[100],
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.0),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Row(
                  children: [
                    Expanded(
                      child: Image.asset(
                          'images/reset2.png'), // Adjust size as needed
                    ),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _buildPasswordInput(),
                          SizedBox(height: 16.0),
                          _buildConfirmPasswordInput(),
                          SizedBox(height: 24.0),
                          _buildResetButton(),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPasswordInput() {
    return TextFormField(
      controller: _passwordController,
      obscureText: _obscurePassword,
      decoration: InputDecoration(
        labelText: 'New Password',
        prefixIcon: Icon(Icons.lock_outline, color: Colors.blue[800]),
        suffixIcon: IconButton(
          icon:
              Icon(_obscurePassword ? Icons.visibility : Icons.visibility_off),
          color: Colors.blue[800],
          onPressed: () {
            setState(() {
              _obscurePassword = !_obscurePassword;
            });
          },
        ),
      ),
    );
  }

  Widget _buildConfirmPasswordInput() {
    return TextFormField(
      controller: _confirmPasswordController,
      obscureText: _obscureConfirmPassword,
      decoration: InputDecoration(
        labelText: 'Confirm Password',
        prefixIcon: Icon(Icons.lock_outline, color: Colors.blue[800]),
        suffixIcon: IconButton(
          icon: Icon(_obscureConfirmPassword
              ? Icons.visibility
              : Icons.visibility_off),
          color: Colors.blue[800],
          onPressed: () {
            setState(() {
              _obscureConfirmPassword = !_obscureConfirmPassword;
            });
          },
        ),
      ),
    );
  }

  Widget _buildResetButton() {
    return SizedBox(
      width: 500, // Set the width to 100 pixels
      child: ElevatedButton(
        onPressed: _resetPassword,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue[600],
          padding: EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.0),
          ),
        ),
        child: Text('Reset Password', style: TextStyle(color: Colors.white)),
      ),
    );
  }
}
