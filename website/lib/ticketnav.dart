import 'package:flutter/material.dart';
import 'tickets.dart';
import 'tickets-snack.dart';
import 'hallTicket.dart';
import 'hallTicket2.dart';

class TicketsNav extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: TicketsNavPage(),
    );
  }
}

class TicketsNavPage extends StatefulWidget {
  @override
  _TicketsNavPageState createState() => _TicketsNavPageState();
}

class _TicketsNavPageState extends State<TicketsNavPage> {
  int _selectedIndex = 0; // Assume "Account" is initially selected.

  final List<Widget> _widgetOptions = <Widget>[
    TicketsTab(), // Custom widget for the Movie tab
    SnacksTab(), // Custom widget for the Snack tab
    HallMovieTab(), // Custom widget for the Hall for a specific movie tab
    HallPersonalTab(), // Custom widget for the Hall for a personal event tab
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: Text("Tickets Dashboard", style: TextStyle(color: Colors.black)),
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(80),
          child: Container(
            color: Colors.white,
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(4, (index) => _buildTabItem(index)),
            ),
          ),
        ),
      ),
      body: Center(
        child: _widgetOptions.elementAt(_selectedIndex),
      ),
    );
  }

  Widget _buildTabItem(int index) {
    bool isSelected = index == _selectedIndex;
    return InkWell(
      onTap: () => setState(() => _selectedIndex = index),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            [
              Icons.movie,
              Icons.food_bank_outlined,
              Icons.movie_edit,
              Icons.person_search_outlined
            ][index],
            color: isSelected ? Colors.blue[800] : Colors.grey,
            size: 24,
          ),
          Text(
            [
              "Movie",
              "Snack",
              "Hall for a specific movie",
              "Hall for a personal event"
            ][index],
            style: TextStyle(
              color: isSelected ? Colors.blue[800] : Colors.grey,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          if (isSelected)
            Container(
              margin: const EdgeInsets.only(top: 5),
              height: 3,
              width: 30,
              decoration: BoxDecoration(
                color: Colors.blue[800],
                borderRadius: BorderRadius.circular(1.5),
              ),
            )
        ],
      ),
    );
  }
}
