// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables

import 'package:flutter/material.dart';
import 'personalEvent.dart';
import 'weekmovie.dart';
import 'snack.dart';

class tickets extends StatelessWidget {
  final String baseUrl;
  const tickets({Key? key, required this.baseUrl}) : super(key: key);
  @override
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      color: Colors.white,
      debugShowCheckedModeBanner: false,
      home: DefaultTabController(
        length: 3, // We have four tabs
        child: MyHomePage(baseUrl: baseUrl),
      ),
    );
  }
}

class MyHomePage extends StatelessWidget {
  //get baseUrl => baseUrl;
  final String baseUrl;
  const MyHomePage({Key? key, required this.baseUrl}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        toolbarHeight: 1,
        bottom: TabBar(
          indicatorColor: Colors.grey[500],
          labelStyle: TextStyle(
            // Styling the text labels
            fontSize: 12.0, // Specify the font size
            // This will not take effect due to labelColor setting
          ),
          labelColor: Colors.grey[500], // Active tab label color
          unselectedLabelColor: Colors.white,
          tabs: [
            Tab(
              text: 'Movie',
              iconMargin: EdgeInsets.only(top: 1),
              icon: Icon(
                Icons.movie_outlined,
                color: Colors.blue,
              ),
            ),
            Tab(
                text: 'Snack',
                iconMargin: EdgeInsets.only(top: 1),
                icon: Icon(
                  Icons.food_bank_outlined,
                  color: Colors.blue,
                )),
            Tab(
                text: 'Specific Event',
                iconMargin: EdgeInsets.only(top: 1),
                icon: Icon(
                  Icons.calendar_month_outlined,
                  color: Colors.blue,
                )),
          ],
        ),
      ),
      body: TabBarView(
        children: [
          weekmovie(baseUrl: baseUrl), // Placeholder for your content
          snack(baseUrl: baseUrl), // Placeholder for your content
          PersonalScreen(baseUrl: baseUrl),
        ],
      ),
    );
  }
}
