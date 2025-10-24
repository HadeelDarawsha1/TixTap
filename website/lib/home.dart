import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';

// Define a model for show data
class Show {
  final String id;
  final String filmName;
  final List<Branch> branches;
  final DateTime showTime;
  final String description;
  final double price;
  final String photo;
  final double rating;
  final DateTime createdAt;
  final DateTime updatedAt;

  Show({
    required this.id,
    required this.filmName,
    required this.branches,
    required this.showTime,
    required this.description,
    required this.price,
    required this.photo,
    required this.rating,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Show.fromJson(Map<String, dynamic> json) {
    var branchesFromJson = json['branches'] as List;
    List<Branch> branchList =
        branchesFromJson.map((i) => Branch.fromJson(i)).toList();

    double parsePrice(dynamic value) {
      if (value is int) {
        return value.toDouble();
      } else if (value is String) {
        return double.tryParse(value) ?? 0.0;
      } else {
        return value; // Assuming it's already a double
      }
    }

    return Show(
      id: json['_id'],
      filmName: json['film_name'],
      branches: branchList,
      showTime: DateTime.parse(json['show_time']),
      description: json['description'],
      price: parsePrice(json['price']),
      photo: json['photo'],
      rating: json['rating'] is double
          ? json['rating']
          : double.tryParse(json['rating'].toString()) ?? 0.0,
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }
}

class Branch {
  final String name;
  final String roomNumber;
  final String branchId;
  final String branchName;

  Branch({
    required this.name,
    required this.roomNumber,
    required this.branchId,
    required this.branchName,
  });

  factory Branch.fromJson(Map<String, dynamic> json) {
    return Branch(
      name: json['name'],
      roomNumber: json['room_number'],
      branchId: json['branch_id']['_id'],
      branchName: json['branch_id']['name'],
    );
  }
}

// Fetch shows from your backend
Future<Map<String, dynamic>> fetchShows() async {
  final response =
      await http.get(Uri.parse('http://localhost:3000/show/shows-week'));

  if (response.statusCode == 200) {
    return jsonDecode(response.body);
  } else {
    throw Exception('Failed to load shows');
  }
}

Future<Map<String, dynamic>> fetchReport() async {
  final response = await http.get(Uri.parse('http://localhost:3000/report'));

  if (response.statusCode == 200) {
    return jsonDecode(response.body);
  } else {
    throw Exception('Failed to load report');
  }
}

// Widget to display shows in a detailed and styled data table
class ShowInfoCard extends StatefulWidget {
  final Map<String, dynamic> shows;

  const ShowInfoCard({Key? key, required this.shows}) : super(key: key);

  @override
  _ShowInfoCardState createState() => _ShowInfoCardState();
}

class _ShowInfoCardState extends State<ShowInfoCard> {
  DateTime selectedDate = DateTime.now();
  Map<String, dynamic>? reportData;

  void _changeDay(int delta) {
    setState(() {
      selectedDate = selectedDate.add(Duration(days: delta));
    });
  }

  void _fetchAndDisplayReport() async {
    try {
      var data = await fetchReport();
      setState(() {
        reportData = data;
      });
    } catch (error) {
      print('Failed to fetch report: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);
    String selectedDay = DateFormat('EEEE').format(selectedDate);
    List<Show> shows = [];

    if (widget.shows[selectedDay] is List<dynamic>) {
      shows = (widget.shows[selectedDay] as List<dynamic>)
              ?.map((showJson) => Show.fromJson(showJson))
              .toList() ??
          [];
    }

    return SingleChildScrollView(
      child: Column(
        children: [
          Card(
            color: Colors.white,
            elevation: 10,
            margin: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: Icon(Icons.arrow_back),
                        onPressed: () => _changeDay(-1),
                      ),
                      Expanded(
                        child: Text(
                          'Shows on ${DateFormat('EEEE, MMMM d').format(selectedDate)}',
                          style: theme.textTheme.titleLarge
                              ?.copyWith(color: Colors.blue),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.arrow_forward),
                        onPressed: () => _changeDay(1),
                      ),
                    ],
                  ),
                  shows.isNotEmpty
                      ? DataTable(
                          headingRowColor:
                              MaterialStateProperty.all(Colors.lightBlue[100]),
                          columns: const [
                            DataColumn(
                                label: Text('Film Name',
                                    textAlign: TextAlign.center)),
                            DataColumn(
                                label: Text('Branch',
                                    textAlign: TextAlign.center)),
                            DataColumn(
                                label:
                                    Text('Time', textAlign: TextAlign.center)),
                          ],
                          rows: _buildRows(shows),
                        )
                      : Text('There are no Shows for today',
                          style: theme.textTheme.titleLarge),
                ],
              ),
            ),
          ),
          SizedBox(
              height:
                  20), // Add spacing between the report table and the button
          ElevatedButton(
            onPressed: _fetchAndDisplayReport,
            style: ElevatedButton.styleFrom(
              foregroundColor: Colors.black,
              backgroundColor: Colors.lightBlue[100], // Button text color
            ),
            child: Text('Show Report'),
          ),

          if (reportData != null) ...[
            SizedBox(
                height:
                    20), // Add spacing between the button and the report table
            _buildReportTable(),
            SizedBox(
                height:
                    20), // Add spacing between the report table and the end of the page
          ],
        ],
      ),
    );
  }

  List<DataRow> _buildRows(List<Show> shows) {
    List<DataRow> rows = [];
    for (Show show in shows) {
      for (Branch branch in show.branches) {
        rows.add(DataRow(
          cells: [
            DataCell(Text(show.filmName, textAlign: TextAlign.center)),
            DataCell(Text(branch.name, textAlign: TextAlign.center)),
            DataCell(Text(DateFormat('HH:mm').format(show.showTime),
                textAlign: TextAlign.center)),
          ],
        ));
      }
    }
    return rows;
  }

  Widget _buildReportTable() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Card(
        color: Colors.white,
        elevation: 8.0,
        shadowColor: Colors.blueGrey.withOpacity(0.5),
        margin: EdgeInsets.all(20.0),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: DataTable(
            headingRowColor: MaterialStateProperty.all(Colors.lightBlue[100]),
            columns: const [
              DataColumn(label: Text('Item')),
              DataColumn(label: Text('Details')),
            ],
            rows: [
              DataRow(cells: [
                DataCell(Text('Total Revenue')),
                DataCell(Text(
                    '₪${reportData!['totalRevenue']?.toStringAsFixed(2) ?? 'N/A'}')),
              ]),
              DataRow(cells: [
                DataCell(Text('Best Branch')),
                DataCell(Text(reportData!['bestBranch'] ?? 'N/A')),
              ]),
              DataRow(cells: [
                DataCell(Text('Most Watched Movie')),
                DataCell(Text(reportData!['mostWatchedMovie'] ?? 'N/A')),
              ]),
              DataRow(cells: [
                DataCell(Text('Most Popular Snack')),
                DataCell(Text(reportData!['mostPopularSnack'] ?? 'N/A')),
              ]),
              DataRow(cells: [
                DataCell(Text('Specific Movie Reservations')),
                DataCell(Text(
                    reportData!['hallCounts']?['specificMovie'].toString() ??
                        'N/A')),
              ]),
              DataRow(cells: [
                DataCell(Text('Personal Event Reservations')),
                DataCell(Text(
                    reportData!['hallCounts']?['personalEvent'].toString() ??
                        'N/A')),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}

class HomeTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              TixtapCard(),
              FutureBuilder<Map<String, dynamic>>(
                future: fetchShows(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.done) {
                    if (snapshot.hasData) {
                      Map<String, dynamic> data = snapshot.data!;
                      return ShowInfoCard(shows: data);
                    } else if (snapshot.hasError) {
                      return Text('Error: ${snapshot.error}');
                    }
                  }
                  return CircularProgressIndicator();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showPostDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("What are you thinking today?"),
          content: TextField(
            autofocus: true,
            decoration: InputDecoration(
              hintText: "Enter your post here",
            ),
            keyboardType: TextInputType.multiline,
            maxLines: null,
          ),
          actions: <Widget>[
            TextButton(
              child: Text("Cancel"),
              onPressed: () => Navigator.of(context).pop(),
            ),
            TextButton(
              child: Text("Post"),
              onPressed: () {
                print("Post submitted");
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }
}

class TixtapCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);
    return Card(
      color: Colors.blue[50],
      elevation: 10,
      margin: EdgeInsets.all(20),
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              'TixTap',
              style:
                  theme.textTheme.headlineSmall?.copyWith(color: Colors.black),
            ),
            SizedBox(height: 20),
            Text(
              'Welcome back to the TixTap Management Portal',
              style: theme.textTheme.bodyLarge?.copyWith(color: Colors.black),
            ),
            SizedBox(height: 10),
            ServiceTile(icon: Icons.my_library_books_sharp, text: 'Tickets'),
            ServiceTile(icon: Icons.location_city, text: 'Branches'),
            ServiceTile(icon: Icons.turn_slight_right_rounded, text: 'Hall'),
            ServiceTile(icon: Icons.tv, text: 'Shows'),
            ServiceTile(icon: Icons.food_bank_outlined, text: 'Snacks'),
            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class ServiceTile extends StatelessWidget {
  final IconData icon;
  final String text;

  const ServiceTile({Key? key, required this.icon, required this.text})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: Colors.blue),
      title: Text(text, style: TextStyle(color: Colors.black)),
    );
  }
}
