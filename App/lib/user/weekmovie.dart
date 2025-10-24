import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'ticketsApp.dart';

class weekmovie extends StatefulWidget {
  final String baseUrl;
  const weekmovie({Key? key, required this.baseUrl}) : super(key: key);

  @override
  _MovieSelectionState createState() => _MovieSelectionState();
}

class _MovieSelectionState extends State<weekmovie> {
  Map<String, dynamic> weeklyMovies = {};
  Map<int, bool> expandedDescription =
      {}; // To track which movie descriptions are expanded
  String currentShowId = '';

  @override
  void initState() {
    super.initState();
    fetchMovies();
  }

  Future<void> fetchMovies() async {
    try {
      final response =
          await http.get(Uri.parse('${widget.baseUrl}/show/shows-week'));
      if (response.statusCode == 200) {
        setState(() {
          weeklyMovies = json.decode(response.body);
        });
      } else {
        throw Exception('Failed to load movie data');
      }
    } catch (e) {
      print("Error fetching data: $e");
    }
  }

  String _convertToPalestineTime(String utcTime) {
    final tz.Location palestine = tz.getLocation('Asia/Gaza');
    final DateTime utcDateTime = DateTime.parse(utcTime).toUtc();
    final tz.TZDateTime palestineDateTime =
        tz.TZDateTime.from(utcDateTime, palestine);
    return palestineDateTime.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('Movies of the week'),
        centerTitle: true,
        backgroundColor: Colors.white,
      ),
      body: ListView(
        children: weeklyMovies.entries
            .map((entry) => buildMovieDay(entry.key, entry.value))
            .toList(),
      ),
    );
  }

  Widget buildMovieDay(String day, dynamic movies) {
    if (movies is! List) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
        //child: Text("No shows available", style: TextStyle(fontSize: 16, color: Colors.grey[500])),
      );
    } else {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(day,
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[700])),
          ),
          Container(
            height: 250, // Adjusted height
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: movies.length,
              itemBuilder: (context, index) {
                return buildMovieCard(movies[index], index);
              },
            ),
          ),
        ],
      );
    }
  }

  Widget buildMovieCard(Map<String, dynamic> movie, int index) {
    bool isExpanded = expandedDescription[index] ?? false;
    // String filim_name=movie['film_name'];
    return GestureDetector(
      onTap: () {
        List<Map<String, String>> typedBranches =
            (movie['branches'] as List<dynamic>).map((branch) {
          return {
            'name': branch['name'] as String,
            'room_number': branch['room_number'] as String,
            //'branch_id': branch['_id'] as String,
            'branch_id': (branch['branch_id'] as Map<String, dynamic>)['_id']
                as String, // Accessing the '_id' within 'branch_id'
          };
        }).toList();

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => TicketsApp(
              baseUrl: widget.baseUrl,
              filmName: movie['film_name'],
              description: movie['description'],
              photo: movie['photo'],
              show_time:
                  _convertToPalestineTime(movie['show_time']), // Converted time
              branches:
                  typedBranches, // Now correctly typed as List<Map<String, String>>
              showId: movie['_id'],
              rating: movie['rating'],
              price: movie['price'].toString(),
            ),
          ),
        );
      },
      child: Container(
        width: 200, // Adjust width as needed
        margin: EdgeInsets.all(8), // Margin around each card
        child: Card(
          color: Colors.lightBlue[50]!,
          elevation: 5,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  // Optional: Adds rounded corners to the image inside the card
                  borderRadius: BorderRadius.circular(4),
                  child: Image.network(
                    '${movie['photo']}',
                    height: 180,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Text(
                    movie['film_name'],
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      expandedDescription[index] = !isExpanded;
                    });
                  },
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8.0),
                    child: Text(
                      isExpanded
                          ? movie['description']
                          : movie['description'].split(" ").take(10).join(" ") +
                              "...",
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                  child: TextButton(
                    onPressed: () => _showMovieDetails(context, movie),
                    child: Text('Show More'),
                    style: TextButton.styleFrom(
                      foregroundColor: Colors
                          .black, // Set your color for the button text here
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

  void _showMovieDetails(BuildContext context, Map<String, dynamic> movie) {
    showDialog(
      context: context,
      // barrierColor: Colors.lightBlue[50]!,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.lightBlue[50]!,
          title: Text(movie['film_name']),
          content: SingleChildScrollView(
            child: Text(
              movie['description'],
              softWrap: true, // Ensures text wraps if longer than line length
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: Text('Close'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }
}
