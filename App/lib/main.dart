import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'globalstate.dart';
import 'user/cart.dart';
import 'user/login.dart';
import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:timezone/data/latest.dart' as tz;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  tz.initializeTimeZones();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => Cart()),
        ChangeNotifierProvider(create: (context) => GlobalState()),
      ],
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  static const String baseUrl = 'http://192.168.1.10:3000';

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'TixTap',
      home: HomePage(baseUrl: baseUrl),
      theme: ThemeData(
        primarySwatch: Colors.blue,
        colorScheme: ColorScheme.light(
          primary: Colors.blue[800]!,
          onPrimary: Colors.white,
          secondary: Colors.blue[500]!,
          onSecondary: Colors.white,
          surface: Colors.white,
          background: Colors.lightBlue[50]!,
          onBackground: Colors.black,
          error: Colors.redAccent,
          onError: Colors.white,
        ),
        fontFamily: "Montserrat",
        scaffoldBackgroundColor: Colors.white,
        textTheme: TextTheme(
          displayLarge: TextStyle(
            fontSize: 36,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
          bodyLarge: TextStyle(
            fontSize: 18,
            color: Colors.black87,
          ),
        ),
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  final String baseUrl;

  const HomePage({required this.baseUrl});

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();

    // Request notification permissions only for non-web platforms
    if (!kIsWeb) {
      AwesomeNotifications().isNotificationAllowed().then((isAllowed) {
        if (!isAllowed) {
          AwesomeNotifications().requestPermissionToSendNotifications();
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.dark);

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
      extendBodyBehindAppBar: true,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.white, Colors.lightBlue[100]!],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ScaleTransition(
                scale: AlwaysStoppedAnimation(1.0),
                child: Text(
                  'Discover, Watch, and Enjoy...',
                  style: Theme.of(context).textTheme.displayLarge,
                ),
              ),
              SizedBox(height: 30),
              AnimatedTextKit(
                animatedTexts: [
                  TypewriterAnimatedText(
                    'Welcome movie lovers! Skip the box office lines and get straight to the popcorn! Here, you can book your tickets, find showtimes for all the latest releases, and enjoy a smooth and convenient moviegoing experience.',
                    textStyle: Theme.of(context).textTheme.bodyLarge,
                    speed: Duration(milliseconds: 100),
                  ),
                ],
                repeatForever: true,
                pause: Duration(milliseconds: 1000),
              ),
              SizedBox(height: 50),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) =>
                            LoginPage(baseUrl: widget.baseUrl)),
                  );
                },
                icon: Icon(Icons.movie_filter),
                label: Text('Get Started'),
                style: ElevatedButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.onPrimary,
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  textStyle: TextStyle(fontSize: 18),
                  padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                  elevation: 10,
                  shadowColor: Colors.blue[300],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
