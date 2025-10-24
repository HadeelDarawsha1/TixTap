import 'package:flutter/material.dart';
import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:test_1/nav.dart';
import 'package:provider/provider.dart';
import 'branch.dart';
import 'forgetpass.dart';
import 'globalstate.dart';
import 'postActions.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => GlobalState(),
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.0),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            foregroundColor: Colors.white,
            backgroundColor: Colors.blue, // Button text color
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8.0),
            ),
          ),
        ),
      ),
      home: LoginScreen(),
    );
  }
}

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  AnimationController? _animationController;
  Animation<double>? _scaleAnimation;

  TextEditingController _emailController = TextEditingController();
  TextEditingController _passwordController = TextEditingController();
  // AnimationController? _animationController;
  //Animation<double>? _scaleAnimation;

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
    _emailController.clear();
    _passwordController.clear();
    _animationController?.dispose();

    super.dispose();
  }

  Future<void> _login(GlobalState globalState) async {
    String email = _emailController.text.trim();
    String password = _passwordController.text.trim();

    try {
      var url = Uri.parse(
          'http://localhost:3000/login/admin'); // Consider changing to https for security
      var response = await http.post(
        url,
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        Map<String, dynamic> userData = json.decode(response.body)["user"];
        globalState.addToState(
          email: email,
          id: userData["_id"],
          firstName: userData["firstName"],
          lastName: userData["lastName"],
          username: userData["username"],
          profilepicture: userData["profilepicture"],
          gender: userData["gender"],
        );
        await postAdminAction(userData["_id"], "login");
        print('Welcommmmme');
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => CinemaAdminHomePage()),
        );
      } else {
        print('Login failed. Please try again.');
        setState(() {
          _loginMessage = 'Login failed. Please try again.';
        });
      }
    } catch (error) {
      print('An error occurred. Please try again later');
      setState(() {
        _loginMessage = 'An error occurred. Please try again later.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: Card(
            color: Colors.white,
            elevation: 30.0,
            margin: EdgeInsets.all(40),
            child: Row(
              children: <Widget>[
                Expanded(
                  flex: 1,
                  child: Image.asset('images/admin.png', fit: BoxFit.cover),
                ),
                Expanded(
                  flex: 1,
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          SizedBox(height: 16),
                          AnimatedBuilder(
                            animation: _scaleAnimation!,
                            builder: (context, child) {
                              return Transform.scale(
                                scale: _scaleAnimation!.value,
                                child: Text(
                                  'TixTap',
                                  style: TextStyle(
                                    fontSize: 36,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.blue[
                                        700]!, // Assert non-null with bang operator
                                    fontStyle: FontStyle.italic,
                                    fontFamily: 'RobotoItalic',
                                  ),
                                ),
                              );
                            },
                          ),
                          SizedBox(height: 16),
                          Text(
                            'Welcome back to the TixTap Management Portal!',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Padding(
                            padding:
                                const EdgeInsets.only(top: 8.0, bottom: 16.0),
                            child: Text(
                              "The Cinema Management Portal awaits your expertise. Effortlessly add new films, manage showtimes, and keep information fresh. Plus, don't forget to check user requests – happy cineplexing!",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 16,
                                height: 1.5,
                              ),
                            ),
                          ),
                          Card(
                            color: Colors.blue[50],
                            margin: EdgeInsets.symmetric(vertical: 8.0),
                            child: Padding(
                              padding: EdgeInsets.all(16.0),
                              child: Column(
                                children: [
                                  TextField(
                                    controller: _emailController,
                                    decoration: InputDecoration(
                                      labelText: 'Email',
                                      prefixIcon: Icon(Icons.email,
                                          color: Colors.blueGrey[600]!),
                                      filled: true,
                                      fillColor: Colors.white,
                                      focusedBorder: OutlineInputBorder(
                                        borderSide: BorderSide(
                                            color: Colors.blueGrey[500]!),
                                        borderRadius: BorderRadius.circular(30),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderSide: BorderSide(
                                            color: Colors.blueGrey[400]!),
                                        borderRadius: BorderRadius.circular(30),
                                      ),
                                    ),
                                    keyboardType: TextInputType.emailAddress,
                                  ),
                                  SizedBox(height: 16),
                                  TextField(
                                    controller: _passwordController,
                                    decoration: InputDecoration(
                                      labelText: 'Password',
                                      prefixIcon: Icon(Icons.lock,
                                          color: Colors.blueGrey[600]!),
                                      filled: true,
                                      fillColor: Colors.white,
                                      focusedBorder: OutlineInputBorder(
                                        borderSide: BorderSide(
                                            color: Colors.blueGrey[500]!),
                                        borderRadius: BorderRadius.circular(30),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderSide: BorderSide(
                                            color: Colors.blueGrey[400]!),
                                        borderRadius: BorderRadius.circular(30),
                                      ),
                                    ),
                                    obscureText: true,
                                  ),
                                  SizedBox(height: 20),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: TextButton(
                                      onPressed: () {
                                        Navigator.pushReplacement(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                ForgetPasswordPage(),
                                          ),
                                        );
                                      },
                                      child: Text(
                                        'Forgot Password?',
                                        style:
                                            TextStyle(color: Colors.blue[700]),
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: 32),
                                  ElevatedButton(
                                    child: Text('Login'),
                                    style: ElevatedButton.styleFrom(
                                      foregroundColor: Colors.white,
                                      backgroundColor: Colors.blue[700],
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 30, vertical: 15),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      elevation: 5,
                                      shadowColor: Colors.blue[300],
                                    ),
                                    onPressed: () {
                                      final globalState =
                                          Provider.of<GlobalState>(context,
                                              listen: false);
                                      _login(globalState);
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
