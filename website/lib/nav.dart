// ignore_for_file: prefer_const_literals_to_create_immutables, prefer_const_constructors

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'main.dart';
import 'globalstate.dart';
//import 'tickets.dart';
import 'branch.dart';
import 'profile.dart';
import 'home.dart';
import 'ticketnav.dart';
import 'snack.dart';
import 'films.dart';
import 'acceptHall.dart';
import 'adminAction.dart';
import 'postActions.dart';

class CinemaAdminHomePage extends StatefulWidget {
  @override
  _CinemaAdminHomePageState createState() => _CinemaAdminHomePageState();
}

class _CinemaAdminHomePageState extends State<CinemaAdminHomePage> {
  int _selectedIndex = 0; // Default index for first tab

  @override
  Widget build(BuildContext context) {
    final globalState = Provider.of<GlobalState>(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Container(
          margin: EdgeInsets.only(left: 20),
          child: Text('Admin Dashboard',
              style: TextStyle(
                  color: Colors.black,
                  fontSize: 22,
                  fontWeight: FontWeight.bold)),
        ),
        actions: [
          _buildUserMenu(globalState),
        ],
      ),
      body: Row(
        children: [
          Container(
            child: NavigationRail(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (int index) {
                setState(() {
                  _selectedIndex = index;
                });
              },
              labelType: NavigationRailLabelType.none,
              leading: SizedBox(height: 80), // Increased space at the top
              groupAlignment: -1.0, // Aligns icons towards the top of the rail
              backgroundColor: Colors.white,
              indicatorColor: Colors.white,
              selectedLabelTextStyle: TextStyle(color: Colors.blue),
              // unselectedLabelTextStyle: TextStyle(color: Colors.grey),
              selectedIconTheme: IconThemeData(color: Colors.blue),
              // unselectedIconTheme: IconThemeData(color: Colors.grey),
              destinations: [
                NavigationRailDestination(
                  icon: //Padding(
                      //   padding: const EdgeInsets.only(
                      //       top: 8.0,
                      //       bottom: 24.0), // Custom padding for the first item
                      //  child:
                      Icon(Icons.home),
                  //),
                  selectedIcon:
                      //  Padding(
                      //   padding: const EdgeInsets.only(top: 8.0, bottom: 24.0),
                      // child:
                      Icon(Icons.home),
                  // ),
                  label: Text('Home'),
                ),
                NavigationRailDestination(
                  icon:
                      // Padding(
                      //   padding: const EdgeInsets.symmetric(vertical: 24.0),
                      //   child:
                      Icon(Icons.my_library_books_sharp),
                  // ),
                  selectedIcon:
                      // Padding(
                      //   padding: const EdgeInsets.symmetric(vertical: 24.0),
                      //   child:
                      Icon(Icons.my_library_books_sharp),
                  // ),
                  label: Text('Tickets'),
                ),
                NavigationRailDestination(
                  icon:
                      // Padding(
                      //   padding: const EdgeInsets.symmetric(vertical: 24.0),
                      //   child:
                      Icon(Icons.location_city),
                  // ),
                  selectedIcon:
                      // Padding(
                      // padding: const EdgeInsets.symmetric(vertical: 24.0),
                      // child:
                      Icon(Icons.location_city),
                  // ),
                  label: Text('Branches'),
                ),
                NavigationRailDestination(
                  icon:
                      // Padding(
                      //   padding: const EdgeInsets.symmetric(vertical: 24.0),
                      //   child:
                      Icon(Icons.notifications),
                  // ),
                  selectedIcon:
                      // Padding(
                      //   padding: const EdgeInsets.symmetric(vertical: 24.0),
                      //   child:
                      Icon(Icons.notifications),
                  // ),
                  label: Text('Notifications'),
                ),
                NavigationRailDestination(
                  icon:
                      //  Padding(
                      //   padding: const EdgeInsets.symmetric(vertical: 24.0),
                      //   child:
                      Icon(Icons.turn_slight_right_rounded),
                  // ),
                  selectedIcon:
                      // Padding(
                      //   padding: const EdgeInsets.symmetric(vertical: 24.0),
                      //   child:
                      Icon(Icons.turn_slight_right_rounded),
                  // ),
                  label: Text('accept personal Ticketes'),
                ),
                NavigationRailDestination(
                  icon:
                      //  Padding(
                      //   padding: const EdgeInsets.symmetric(vertical: 24.0),
                      //   child:
                      Icon(Icons.tv),
                  // ),
                  selectedIcon:
                      // Padding(
                      //   padding: const EdgeInsets.symmetric(vertical: 24.0),
                      //   child:
                      Icon(Icons.tv),
                  // ),
                  label: Text('Shows'),
                ),
                NavigationRailDestination(
                  icon:
                      // Padding(
                      //   padding: const EdgeInsets.symmetric(vertical: 24.0),
                      //   child:
                      Icon(Icons.food_bank_outlined),
                  // ),
                  selectedIcon:
                      // Padding(
                      //   padding: const EdgeInsets.symmetric(vertical: 24.0),
                      //   child:
                      Icon(Icons.food_bank_outlined),
                  // ),
                  label: Text('Snacks'),
                ),
              ],
            ),
          ),
          VerticalDivider(width: 1),
          Expanded(
            child: _selectedIndex < 0 || _selectedIndex >= _pages.length
                ? Center(child: Text('No page selected'))
                : _pages[_selectedIndex],
          ),
        ],
      ),
    );
  }

  Widget _buildUserMenu(GlobalState globalState) {
    return PopupMenuButton<int>(
      color: Colors.white,
      surfaceTintColor: Colors.white,
      onSelected: (item) => _handleMenuSelection(context, item),
      itemBuilder: (context) => [
        PopupMenuItem<int>(value: 0, child: Text('Edit Profile')),
        //PopupMenuItem<int>(value: 1, child: Text('Settings')),
        PopupMenuItem<int>(value: 1, child: Text('Log Out')),
      ],
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          children: [
            Text(globalState.username, style: TextStyle(color: Colors.black)),
            SizedBox(width: 8),
            CircleAvatar(
              radius: 15,
              backgroundImage:
                  AssetImage('userimages/${globalState.profilepicture}'),
            ),
            Icon(Icons.arrow_drop_down, color: Colors.black),
          ],
        ),
      ),
    );
  }

  void _handleMenuSelection(BuildContext context, int item) {
    switch (item) {
      case 0:
        Navigator.of(context)
            .push(MaterialPageRoute(builder: (context) => ProfilePage()));
        break;
      case 1:
        postAdminAction(
            "${Provider.of<GlobalState>(context, listen: false).id}", "Logout");
        Provider.of<GlobalState>(context, listen: false).addToState();
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => MyApp()),
        );
        break;
    }
  }

  final List<Widget> _pages = [
    HomeTab(),
    TicketsNavPage(),
    BranchesTab(),
    AdminActionTab(),
    AcceptHallTab(),
    FilmList(),
    SnackAdminApp(),
  ];
}
