// ignore_for_file: prefer_const_constructors, prefer_final_fields, library_private_types_in_public_api

import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/user/methods.dart';
import 'package:provider/provider.dart';
import '../globalstate.dart';
import 'cart.dart';
import 'home.dart';
import 'rsestpass.dart';
import 'tickets.dart';
import 'notifications.dart';
import 'chat.dart';
import 'editProfile.dart';
import 'managecard.dart';
import 'profileTicket.dart';
import 'userlist.dart';

class UserHomePage extends StatefulWidget {
  final String baseUrl;
  const UserHomePage({Key? key, required this.baseUrl}) : super(key: key);

  @override
  _UserHomePageState createState() => _UserHomePageState();
}

class _UserHomePageState extends State<UserHomePage> {
  int _selectedIndex = 0;
  late List<Widget> _widgetOptions;
  String? userId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    userId = Provider.of<GlobalState>(context).id;
  }

  @override
  void initState() {
    super.initState();
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void triggerNotification() {
    AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: 10,
        channelKey: 'basic_channel',
        title: 'Hii', // You can set a title here if you want
        body: 'Hii Amona',
        displayOnForeground:
            true, // Make sure it shows while the app is in the foreground
        displayOnBackground:
            true, // Shows the notification even when the app is in the background
        largeIcon: 'images/logo.jpeg', // Optionally set a large icon
        notificationLayout: NotificationLayout.Default,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    userId = Provider.of<GlobalState>(context)
        .id; // Make sure we get the latest userID

    List<Widget> _widgetOptions = [
      home(baseUrl: widget.baseUrl),
      tickets(baseUrl: widget.baseUrl),
      UserSelectionScreen(),
      Notifications(baseUrl: widget.baseUrl),
      CartPage(userId: userId!, baseUrl: widget.baseUrl),
    ];
    return Scaffold(
      appBar: AppBar(
        surfaceTintColor: Colors.blue,
        backgroundColor: Colors.transparent,
        centerTitle: true,
        title: Text(
          "TixTap",
          style: TextStyle(
            fontSize: 30.0,
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: Builder(
          builder: (BuildContext context) {
            return GestureDetector(
              onTap: () {
                Scaffold.of(context).openDrawer();
              },
              child: Container(
                padding: EdgeInsets.all(5.0),
                child: CircleAvatar(
                  // backgroundImage: AssetImage("globalState.profilepicture"),
                  //backgroundImage: AssetImage(Provider.of<GlobalState>(context).profilepicture),
                  backgroundImage: AssetImage(
                      "userimages/${Provider.of<GlobalState>(context).profilepicture}"),

                  radius: 30.0,
                ),
              ),
            );
          },
        ),
      ),
      drawer: Drawer(
        backgroundColor: Colors.black.withOpacity(0.3),
        child: Consumer<GlobalState>(
          builder: (context, globalState, child) {
            return ListView(
              children: [
                Container(
                  height: 180, // Fixed height for DrawerHeader
                  child: DrawerHeader(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          backgroundImage: AssetImage(
                              "userimages/${Provider.of<GlobalState>(context, listen: false).profilepicture}"),
                          radius: 30,
                        ),
                        SizedBox(height: 12),
                        Text(
                          '${globalState.firstName} ${globalState.lastName}', // Display user's name fetched from the database
                          style: TextStyle(
                            fontSize: 20,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          globalState
                              .email, // Display user's email fetched from the database
                          style: TextStyle(fontSize: 16, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ),
                ListTile(
                  title: Text(
                    "Edit Profile",
                    style: TextStyle(
                      color: Colors.white, // Set the text color to white
                    ),
                  ),
                  leading: Icon(Icons.person, color: Color(0xFFD3D3D3)),
                  onTap: () {
                    // Correct navigation
                    Navigator.pop(context); // Close the drawer first
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            EditProfile(baseUrl: widget.baseUrl),
                      ),
                    );
                  },
                ),
                ListTile(
                  title: Text(
                    "Reset Password",
                    style: TextStyle(
                      color: Colors.white, // Set the text color to white
                    ),
                  ),
                  leading: Icon(Icons.lock, color: Color(0xFFD3D3D3)),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ResetPassPage(
                          baseUrl: widget.baseUrl,
                          email: globalState.email,
                        ),
                      ),
                    );
                  },
                ),
                ListTile(
                  title: Text(
                    "Card",
                    style: TextStyle(
                      color: Colors.white, // Set the text color to white
                    ),
                  ),
                  leading: Icon(Icons.card_membership_rounded,
                      color: Color(0xFFD3D3D3)),
                  onTap: () {
                    // Correct navigation
                    Navigator.pop(context); // Close the drawer first
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CardPage(
                            baseUrl: widget.baseUrl,
                            userId:
                                Provider.of<GlobalState>(context, listen: false)
                                    .id),
                      ),
                    );
                  },
                ),
                ListTile(
                  title: Text(
                    "Tickets",
                    style: TextStyle(
                      color: Colors.white, // Set the text color to white
                    ),
                  ),
                  leading: Icon(Icons.my_library_books_sharp,
                      color: Color(0xFFD3D3D3)),
                  onTap: () {
                    // Correct navigation
                    Navigator.pop(context); // Close the drawer first
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            ProfileTicket(baseUrl: widget.baseUrl),
                      ),
                    );
                  },
                ),
                ListTile(
                  title: Text(
                    "Sign Out",
                    style: TextStyle(
                      color: Colors.white, // Set the text color to white
                    ),
                  ),
                  leading:
                      Icon(Icons.output_outlined, color: Color(0xFFD3D3D3)),
                  onTap: () {
                    logOut();
                    // triggerNotification();
                    Provider.of<GlobalState>(context, listen: false)
                        .addToState();
                    Navigator.popUntil(context, (route) => route.isFirst);
                  },
                ),
              ],
            );
          },
        ),
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: _widgetOptions,
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
              icon: Icon(Icons.my_library_books_sharp), label: 'Tickets'),
          BottomNavigationBarItem(
              icon: Icon(Icons.message_outlined), label: 'Messages'),
          BottomNavigationBarItem(
              icon: Icon(Icons.notifications), label: 'Notifications'),
          BottomNavigationBarItem(
              icon: Icon(Icons.shopping_bag_outlined), label: 'Cart'),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.blue[800],
        unselectedItemColor: Colors.grey[700],
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed, // Fixed type for more than 3 items
      ),
    );
  }
}
