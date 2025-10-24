import 'package:flutter/material.dart';
import 'dart:math';
import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';
//import 'package:test_1/user/login.dart';
import 'rsestpass.dart';

class ForgetPasswordPage extends StatefulWidget {
  final String baseUrl;
  const ForgetPasswordPage({Key? key, required this.baseUrl}) : super(key: key);

  @override
  _ForgetPasswordPageState createState() => _ForgetPasswordPageState();
}

class _ForgetPasswordPageState extends State<ForgetPasswordPage>
    with SingleTickerProviderStateMixin {
  TextEditingController _emailController = TextEditingController();
  bool _verificationVisible = false;
  String _verificationCode = '';
  List<TextEditingController> _verificationCodeControllers =
      List.generate(6, (index) => TextEditingController());
  List<FocusNode> _focusNodes = List.generate(6, (index) => FocusNode());
  AnimationController? _animationController;
  Animation<double>? _scaleAnimation;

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
    _verificationCodeControllers.forEach((controller) => controller.dispose());
    _focusNodes.forEach((node) => node.dispose());
    _animationController?.dispose();

    super.dispose();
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
                      color: Colors.black, // darker text for better visibility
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
      body: Container(
        padding: EdgeInsets.all(20.0),
        color: Colors.white,
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedBuilder(
                  animation: _scaleAnimation!,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: _scaleAnimation!.value,
                      child: Text(
                        'Forget Password',
                        style: TextStyle(
                          fontSize: 26,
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
                Card(
                  elevation: 50,
                  shadowColor: Colors.black,
                  margin: EdgeInsets.all(20.0),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Container(
                      height: 300,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          FadeInAnimation(),
                          TextField(
                            controller: _emailController,
                            decoration: InputDecoration(
                              labelText: 'Enter your email',
                              labelStyle: TextStyle(color: Colors.black),
                              enabledBorder: OutlineInputBorder(
                                borderSide: BorderSide(color: Colors.blueGrey),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderSide: BorderSide(color: Colors.blueGrey),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              filled: true,
                              fillColor: Colors.white,
                            ),
                            style: TextStyle(color: Colors.blueGrey[800]),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _sendVerificationCode,
                  style: ElevatedButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: Colors.blue[300],
                    padding: EdgeInsets.symmetric(horizontal: 50, vertical: 15),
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

  void _verifyCode() {
    String code = _verificationCodeControllers
        .map((controller) => controller.text)
        .join();
    if (code == _verificationCode) {
      Navigator.push(
          context,
          MaterialPageRoute(
              builder: (context) => ResetPassPage(
                  baseUrl: widget.baseUrl, email: _emailController.text)));
      //   Navigator.push(context, MaterialPageRoute(builder: (context) => ResetPassPage(email: _emailController.text)));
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

  void sendEmail(String email, String code) {
    String username = 's11941236@stu.najah.edu';
    String password = 'am0568138500na277';
    final smtpServer = gmail(username, password);

    final message = Message()
      ..from = Address(username, 'TixTap')
      ..recipients.add(email)
      ..subject = 'Reset Password Verification Code ${DateTime.now()}'
      ..text = 'Your reset code is: $code';

    try {
      final sendReport = send(message, smtpServer);
      print('Verification Code sent: $sendReport');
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
          color: Colors.black,
          fontSize: 16,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}
