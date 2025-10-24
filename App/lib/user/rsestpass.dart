// ignore_for_file: unused_field

import 'package:flutter/material.dart';
import 'package:flutter_application_1/user/methods.dart';
import 'login.dart';

import 'package:http/http.dart' as http;
import 'dart:convert';

class ResetPassPage extends StatefulWidget {
  final String baseUrl;
  final String email;

  const ResetPassPage({Key? key, required this.baseUrl, required this.email})
      : super(key: key);

  // const ResetPassPage({Key? key,required this.email}) : super(key: key);

  @override
  _ResetPassPageState createState() => _ResetPassPageState();
}

class _ResetPassPageState extends State<ResetPassPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _offsetAnimation;
  late Animation<double> _scaleAnimation;
  String cpassword = getTextFieldValue();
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

      var url = Uri.parse('${widget.baseUrl}/users');
      var response = await http.put(
        url,
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        updatePassword(email, cpassword, _confirmPasswordController.text);
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              backgroundColor: Colors.white,

              icon: Icon(
                Icons.beenhere_outlined,
                color: Colors.blue,
              ),
              // SizedBox(width: 10),
              title: Text(
                'Password Reset '
                'successfuly',
                style: TextStyle(color: Colors.black),
              ),

              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: Text('Done',
                      style: TextStyle(color: Colors.black, fontSize: 20)),
                ),
              ],
            );
          },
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
              backgroundColor: Colors.white,
              title: Row(
                children: [
                  Icon(
                    Icons.error,
                    color: Colors.red,
                  ),
                  SizedBox(width: 10),
                  Text(
                    'Password Reset Failed',
                    style: TextStyle(color: Colors.black),
                  ),
                ],
              ),
              content: Text(
                'Password reset failed. Please try again.',
                style: TextStyle(color: Colors.black),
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
            backgroundColor: Colors.white,
            title: Row(
              children: [
                Icon(
                  Icons.error,
                  color: Colors.red,
                ),
                SizedBox(width: 10),
                Text(
                  'Error',
                  style: TextStyle(color: Colors.black),
                ),
              ],
            ),
            content: Text(
              'An error occurred. Please try again later.',
              style: TextStyle(color: Colors.black),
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
        title: Text(
          'Reset Password',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.transparent, // Light Blue
        elevation: 0,
      ),
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFFFFFFFF), // White at the top
                  Color(0xFFBBDEFB), // Very light blue at the bottom
                ],
              ),
            ),
          ),
          Center(
            child: Padding(
              padding: EdgeInsets.fromLTRB(10.0, 2.0, 10.0, 10.0),
              child: SingleChildScrollView(
                child: Card(
                  color: Colors.white, // White card for better contrast
                  shadowColor: Color(0xFFBBDEFB),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                  elevation: 20.0,
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextFormField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          decoration: InputDecoration(
                            labelText: 'New Password',
                            prefixIcon: Icon(Icons.lock_outline,
                                color: Color(0xFF2196F3)), // Blue icon
                            suffixIcon: IconButton(
                              onPressed: () {
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                              },
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                                color: Color(0xFF2196F3), // Blue icon
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 20.0),
                        TextFormField(
                          controller: _confirmPasswordController,
                          obscureText: _obscureConfirmPassword,
                          decoration: InputDecoration(
                            labelText: 'Confirm Password',
                            prefixIcon: Icon(Icons.lock_outline,
                                color: Color(0xFF2196F3)), // Blue icon
                            suffixIcon: IconButton(
                              onPressed: () {
                                setState(() {
                                  _obscureConfirmPassword =
                                      !_obscureConfirmPassword;
                                });
                              },
                              icon: Icon(
                                _obscureConfirmPassword
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                                color: Color(0xFF2196F3), // Blue icon
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 20.0),
                        ElevatedButton(
                          onPressed: _resetPassword,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Color(0xFF90CAF9), // Light Blue
                            padding: EdgeInsets.symmetric(vertical: 15),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30.0),
                            ),
                          ),
                          child: Text(
                            'Reset Password',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                        SizedBox(height: 20.0),
                        TextButton(
                          onPressed: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    LoginPage(baseUrl: widget.baseUrl),
                                // LoginPage(),
                              ),
                            );
                          },
                          child: Text(
                            'Back to Login',
                            style: TextStyle(
                                color: Color(0xFF2196F3)), // Blue text
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
