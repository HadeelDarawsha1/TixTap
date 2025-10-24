import 'package:flutter/material.dart';
import 'package:flutter_application_1/user/methods.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'signup.dart';
import 'userh.dart';
import 'forgetpass.dart';
import '../globalstate.dart';

import 'package:provider/provider.dart';

String getTextFieldValue() {
  return pass;
}

late String pass;

class LoginPage extends StatefulWidget {
  final String baseUrl;
  const LoginPage({Key? key, required this.baseUrl}) : super(key: key);

  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage>
    with SingleTickerProviderStateMixin {
  TextEditingController _emailController = TextEditingController();
  TextEditingController _passwordController = TextEditingController();

  AnimationController? _animationController;
  Animation<double>? _scaleAnimation;

  String _loginMessage = '';

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _animationController!, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.clear();
    _animationController?.dispose();
    super.dispose();
  }

  Future<void> _login(GlobalState globalState) async {
    String email = _emailController.text.trim();
    String password = _passwordController.text.trim();
    pass = _passwordController.text.trim();
    try {
      var url = Uri.parse('${widget.baseUrl}/login');
      var response = await http.post(
        url,
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        logIn(email, password);
        getTextFieldValue();
        Map<String, dynamic> userData = json.decode(response.body)["user"];
        globalState.addToState(
          email: email,
          id: userData["_id"],
          firstName: userData["firstName"],
          lastName: userData["lastName"],
          profilepicture: userData["profilepicture"],
          username: userData['username'],
          gender: userData['gender'],
        );

        Navigator.push(
          context,
          MaterialPageRoute(
              builder: (context) => UserHomePage(baseUrl: widget.baseUrl)),
          // MaterialPageRoute(builder: (context) => UserHomePage()),
        );
      } else {
        setState(() {
          _loginMessage = 'Login failed. Please try again.';
        });
      }
    } catch (error) {
      setState(() {
        _loginMessage = 'An error occurred. Please try again later.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipOval(
              child: Image.asset('images/logo.jpeg', height: 50),
            ),
            SizedBox(width: 10),
            Transform.translate(
              offset: Offset(0, 4),
              child: Flexible(
                child: RichText(
                  text: TextSpan(
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      decoration: TextDecoration.none,
                    ),
                    children: [
                      TextSpan(text: 'Tix'),
                      TextSpan(
                          text: 'Tap',
                          style: TextStyle(
                              color: Theme.of(context).colorScheme.primary)),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedBuilder(
                animation: _scaleAnimation!,
                builder: (context, child) {
                  return Transform.scale(
                    scale: _scaleAnimation!.value,
                    child: Text(
                      'Login',
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: Colors
                            .blue[700]!, // Assert non-null with bang operator
                        fontStyle: FontStyle.italic,
                        fontFamily: 'RobotoItalic',
                      ),
                    ),
                  );
                },
              ),
              SizedBox(height: 20),
              Card(
                elevation: 8.0,
                shadowColor: Colors.blueGrey.withOpacity(0.5),
                margin: EdgeInsets.all(20.0),
                child: Padding(
                  padding: EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      TextField(
                        controller: _emailController,
                        decoration: InputDecoration(
                          labelText: 'Email',
                          prefixIcon:
                              Icon(Icons.email, color: Colors.blueGrey[600]!),
                          filled: true,
                          fillColor: Colors.white,
                          focusedBorder: OutlineInputBorder(
                            borderSide:
                                BorderSide(color: Colors.blueGrey[500]!),
                            borderRadius: BorderRadius.circular(30),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderSide:
                                BorderSide(color: Colors.blueGrey[400]!),
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        keyboardType: TextInputType.emailAddress,
                      ),
                      SizedBox(height: 20.0),
                      TextField(
                        controller: _passwordController,
                        decoration: InputDecoration(
                          labelText: 'Password',
                          prefixIcon:
                              Icon(Icons.lock, color: Colors.blueGrey[600]!),
                          filled: true,
                          fillColor: Colors.white,
                          focusedBorder: OutlineInputBorder(
                            borderSide:
                                BorderSide(color: Colors.blueGrey[500]!),
                            borderRadius: BorderRadius.circular(30),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderSide:
                                BorderSide(color: Colors.blueGrey[400]!),
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        obscureText: true,
                      ),
                      SizedBox(height: 20),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => ForgetPasswordPage(
                                    baseUrl: widget.baseUrl)),
                            // MaterialPageRoute(builder: (context) => ForgetPasswordPage()),
                          ),
                          child: Text(
                            'Forgot Password?',
                            style: TextStyle(color: Colors.blue[700]),
                          ),
                        ),
                      ),
                      SizedBox(height: 30.0),
                      ElevatedButton(
                        onPressed: () => _login(context.read<GlobalState>()),
                        child: Text('Login'),
                        style: ElevatedButton.styleFrom(
                          foregroundColor: Colors.white,
                          backgroundColor: Colors.blue[700]!,
                          padding: EdgeInsets.symmetric(
                              horizontal: 30, vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          elevation: 5,
                          shadowColor: Colors.blue[300],
                        ),
                      ),
                      SizedBox(height: 20),
                      Text(
                        _loginMessage,
                        style: TextStyle(
                          color: Colors.red,
                          fontSize: 16,
                        ),
                      ),
                      SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('Don\'t have an account? ',
                              style: TextStyle(
                                  color: Colors.blueGrey[400], fontSize: 16)),
                          GestureDetector(
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) =>
                                      SignupPage(baseUrl: widget.baseUrl)),
                              // MaterialPageRoute(builder: (context) => SignupPage()),
                            ),
                            child: Text('Sign Up',
                                style: TextStyle(
                                    color: Colors.blue[300]!,
                                    fontSize: 16,
                                    fontWeight: FontWeight
                                        .bold)), // Assert non-null with bang operator
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
