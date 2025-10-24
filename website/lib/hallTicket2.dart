import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class HallPersonalTab extends StatefulWidget {
  @override
  _HallPersonalTabState createState() => _HallPersonalTabState();
}

class _HallPersonalTabState extends State<HallPersonalTab> {
  List<dynamic> halls = [];
  bool isLoading = true;

  // Assume your API endpoint URL is defined here
  final String apiEndpoint =
      'http://localhost:3000/hall/personal event'; // Replace with your actual endpoint

  @override
  void initState() {
    super.initState();
    fetchHalls();
  }

  Future<void> fetchHalls() async {
    try {
      final response = await http.get(Uri.parse(apiEndpoint),
          headers: {'Content-Type': 'application/json'});

      if (response.statusCode == 200) {
        setState(() {
          halls = json.decode(response.body);
          isLoading = false;
        });
      } else {
        setState(() {
          isLoading = false;
        });
        print('Failed to load halls with status code: ${response.statusCode}');
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      print('Error fetching halls: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('Booked Halls Overview'),
        backgroundColor: Colors.white,
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : halls.isEmpty
              ? Center(child: Text('No booked halls found'))
              : ListView.builder(
                  itemCount: halls.length,
                  itemBuilder: (context, index) {
                    var hall = halls[index];
                    var user = hall[
                        'user_id']; // Make sure this matches your API response structure
                    return ListTile(
                      leading: Icon(
                        Icons.done_outline_sharp,
                        color: Colors.blue,
                      ),
                      title: Text(hall['title']),
                      subtitle: Text(
                          '${user['firstName']} ${user['lastName']} - ${user['email']}'),
                      trailing: Text(hall['type'],
                          style: TextStyle(color: Colors.blue)),
                      onTap: () {
                        showDialog(
                            context: context,
                            builder: (BuildContext context) {
                              return AlertDialog(
                                backgroundColor: Colors.white,
                                title: Text("Details for ${hall['title']}"),
                                content: SingleChildScrollView(
                                  child: ListBody(
                                    children: <Widget>[
                                      ListTile(
                                        leading: Icon(
                                          Icons.person,
                                          color: Colors.blue,
                                        ),
                                        title: Text(
                                            "${user['firstName']} ${user['lastName']}"),
                                        subtitle:
                                            Text("Email: ${user['email']}"),
                                      ),
                                      ListTile(
                                        leading: Icon(
                                          Icons.description,
                                          color: Colors.blue,
                                        ),
                                        title: Text("Description"),
                                        subtitle:
                                            Text("${hall['description']}"),
                                      ),
                                      ListTile(
                                        leading: Icon(
                                          Icons.category,
                                          color: Colors.blue,
                                        ),
                                        title: Text("Type"),
                                        subtitle: Text("${hall['type']}"),
                                      ),
                                      ListTile(
                                        leading: Icon(
                                          Icons.bookmark,
                                          color: Colors.blue,
                                        ),
                                        title: Text("Booked Status"),
                                        subtitle:
                                            Text(hall['booked'] ? "Yes" : "No"),
                                      ),
                                      // Optionally, add more details here if available, e.g., booking date
                                    ],
                                  ),
                                ),
                                actions: <Widget>[
                                  TextButton(
                                    onPressed: () {
                                      Navigator.of(context).pop();
                                    },
                                    child: Text('Close',
                                        style: TextStyle(color: Colors.blue)),
                                  ),
                                  // Additional buttons can be added here for other actions
                                ],
                              );
                            });
                      },
                    );
                  },
                ),
    );
  }
}
