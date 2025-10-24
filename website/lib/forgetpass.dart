import 'package:flutter/material.dart';
import 'dart:math';
// ignore: depend_on_referenced_packages
import 'package:mailer/mailer.dart';
// ignore: depend_on_referenced_packages
import 'package:mailer/smtp_server.dart';
import 'main.dart';
//import 'package:test_1/user/login.dart';
import 'rsestpass.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ForgetPasswordPage extends StatefulWidget {
  //final String baseUrl;

  // const ForgetPasswordPage({Key? key, required this.baseUrl}) : super(key: key);

  @override
  _ForgetPasswordPageState createState() => _ForgetPasswordPageState();
}

class _ForgetPasswordPageState extends State<ForgetPasswordPage> {
  TextEditingController _emailController = TextEditingController();
  bool _verificationVisible = false;
  String _verificationCode = '';
  List<TextEditingController> _verificationCodeControllers =
      List.generate(6, (index) => TextEditingController());
  List<FocusNode> _focusNodes = List.generate(6, (index) => FocusNode());

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _verificationCodeControllers.forEach((controller) => controller.dispose());
    _focusNodes.forEach((node) => node.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        iconTheme: IconThemeData(color: Colors.blue[800]),
        leading: Builder(
          builder: (BuildContext context) {
            return IconButton(
              icon: Icon(Icons.arrow_back),
              onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (context) => MyApp()),
                (Route<dynamic> route) => false,
              ),
            );
          },
        ),
      ),
      body: Center(
        child: Card(
          margin: EdgeInsets.all(20.0),
          child: Container(
            width: MediaQuery.of(context).size.width * 0.9,
            height: MediaQuery.of(context).size.width * 0.5,
            child: Row(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(10.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        FadeInAnimation(), // Replace with your FadeInAnimation widget.
                        SizedBox(height: 20),
                        TextField(
                          controller: _emailController,
                          decoration: InputDecoration(
                            labelText: 'Enter your email',
                            labelStyle: TextStyle(color: Colors.blue[800]),
                            enabledBorder: OutlineInputBorder(
                              borderSide: BorderSide(color: Colors.blue),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(color: Colors.blue),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            filled: true,
                            fillColor: Colors.blue[50],
                          ),
                          style: TextStyle(color: Colors.blueGrey[800]),
                        ),
                        SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: _sendVerificationCode,
                          style: ElevatedButton.styleFrom(
                            foregroundColor: Colors.white,
                            backgroundColor: Colors.blue[700],
                            padding: EdgeInsets.symmetric(
                                horizontal: 50, vertical: 15),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: Text('Send Verification Code'),
                        ),
                        Visibility(
                          visible: _verificationVisible,
                          child: Column(
                            children: [
                              SizedBox(height: 20),
                              _buildVerificationCodeFields(),
                              SizedBox(height: 20),
                              ElevatedButton(
                                onPressed: _verifyCode,
                                style: ElevatedButton.styleFrom(
                                  foregroundColor: Colors.white,
                                  backgroundColor: Colors.blue[700],
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 50, vertical: 15),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                child: Text('Verify Code'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Container(
                  width: MediaQuery.of(context).size.width *
                      0.5, // Half the size of the card width.
                  height: MediaQuery.of(context).size.width *
                      0.5, // Same as card height.
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage(
                          'images/forget.jpg'), // Replace with your image asset.
                      fit: BoxFit.cover,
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

  void _sendVerificationCode() {
    if (_emailController.text.isEmpty) {
      _showAlertDialog("Error", "Please enter your email.");
    } else {
      _verificationCode = _generateRandomCode(6);
      sendEmail(_emailController.text, _verificationCode);
      setState(() => _verificationVisible = true);
    }
  }

  Future<void> _verifyCode() async {
    print('hello');

    String code = _verificationCodeControllers
        .map((controller) => controller.text)
        .join();
    if (code == _verificationCode) {
      Navigator.push(
          context,
          MaterialPageRoute(
              builder: (context) =>
                  ResetPassPage(email: _emailController.text)));
    } else {
      _showAlertDialog(
          "Error", "Verification code is incorrect. Please try again.");
      _verificationCodeControllers.forEach((controller) => controller.clear());
      FocusScope.of(context).requestFocus(_focusNodes.first);
    }
  }

  Widget _buildVerificationCodeFields() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: List.generate(
        6,
        (index) => SizedBox(
          width: 40,
          height: 40,
          child: TextField(
            focusNode: _focusNodes[index],
            controller: _verificationCodeControllers[index],
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.blue[50],
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
            ),
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18, color: Colors.blueGrey[800]),
            onChanged: (value) {
              if (value.length == 1) {
                if (index < 5) {
                  _focusNodes[index + 1].requestFocus();
                } else {
                  _focusNodes[index].unfocus();
                }
              }
            },
          ),
        ),
      ),
    );
  }
/*
  Future sendEmail(String email, String code)async {
    String username = 's11941236@stu.najah.edu';
    String password = 'am0568138500na277';
    final smtpServer = gmail(username, password);

    final message = Message()
      ..from = Address(username, 'TixTap')
      ..recipients.add(email)
      ..subject = 'Reset Password Verification Code ${DateTime.now()}'
      ..text = 'Your reset code is: $code';

  try {
  final sendReport = await send(message, smtpServer);
  print('Verification Code sent: $sendReport');
} catch (e) {
  print('Error sending email: $e');
}

  }
  */

  Future<void> sendEmail(String email, String code) async {
    print(email);
    print(code);
    try {
      var url = Uri.parse('http://localhost:3000/users/send-email');
      //var response = await http.post(url, body: json.encode({'email': email, 'code': code}));
      var response = await http.post(url,
          headers: {'Content-Type': 'application/json'},
          body: json.encode({'email': email, 'code': code}));

      if (response.statusCode == 200) {
        print('Email sent successfully');
      } else {
        print('Failed to send email');
        print('Status Code: ${response.statusCode}');
        print('Response Body: ${response.body}');
      }
    } catch (e) {
      print('Error sending email: $e');
    }
  }

  void _showAlertDialog(String title, String content) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.blue[50],
          title: Text(title, style: TextStyle(color: Colors.blue[800])),
          content: Text(content, style: TextStyle(color: Colors.blueGrey[800])),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('OK', style: TextStyle(color: Colors.blue[300])),
            ),
          ],
        );
      },
    );
  }

  String _generateRandomCode(int length) {
    const chars = '0123456789';
    Random random = Random();
    return String.fromCharCodes(Iterable.generate(
        length, (_) => chars.codeUnitAt(random.nextInt(chars.length))));
  }
}

class FadeInAnimation extends StatefulWidget {
  @override
  _FadeInAnimationState createState() => _FadeInAnimationState();
}

class _FadeInAnimationState extends State<FadeInAnimation>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  Animation<double>? _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );
    _animation = Tween(begin: 0.0, end: 1.0).animate(_controller!);
    _controller!.forward();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _animation!,
      child: Text(
        "Enter your email to receive a verification code",
        style: TextStyle(
          color: Colors.blue[800],
          fontSize: 16,
        ),
      ),
    );
  }
}
