import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart'; // Import the intl package

class Ticket {
  final String userName;
  final String userEmail;
  final List<String>
      seatNumbers; // This now correctly handles List<String> since it includes booking status
  final double price;
  final String discountDescription;

  Ticket({
    required this.userName,
    required this.userEmail,
    required this.seatNumbers,
    required this.price,
    required this.discountDescription,
  });

  factory Ticket.fromJson(Map<String, dynamic> json) {
    List<String> parseSeatNumbers(List<dynamic> seatNumbersList) {
      return seatNumbersList.map((s) => s.toString()).toList();
    }

    return Ticket(
      userName: json['userName'] ?? 'Unknown',
      userEmail: json['userEmail'] ?? 'no-email@example.com',
      seatNumbers: parseSeatNumbers(json['seatNumbers'] as List<dynamic>),
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      discountDescription: json['discountDescription'] ?? 'No discount',
    );
  }
}

class Show {
  final String showName;
  final String showPhoto;
  final DateTime showTime;
  final List<Ticket> tickets;
  final String branchName;

  Show({
    required this.showName,
    required this.showPhoto,
    required this.showTime,
    required this.tickets,
    required this.branchName,
  });

  factory Show.fromJson(Map<String, dynamic> json) {
    List<Ticket> ticketsList = (json['tickets'] as List)
        .map((i) => Ticket.fromJson(i as Map<String, dynamic>))
        .toList();

    String parseBranchName(List<dynamic> branches) {
      return branches.isNotEmpty
          ? branches[0]['branchName'] as String
          : 'Default Branch';
    }

    return Show(
      showName: json['showName'] ?? 'Unnamed Show',
      showPhoto: json['showPhoto'] ?? 'default.png',
      showTime: DateTime.parse(json['showTime']),
      tickets: ticketsList,
      branchName: parseBranchName(json['branches'] as List<dynamic>),
    );
  }
}

class TicketsTab extends StatefulWidget {
  @override
  _TicketsTabState createState() => _TicketsTabState();
}

class _TicketsTabState extends State<TicketsTab> {
  Future<List<Show>> _fetchShows() async {
    final response =
        await http.get(Uri.parse('http://localhost:3000/ticket/get'));

    if (response.statusCode == 200) {
      List jsonResponse = json.decode(response.body) as List;
      return jsonResponse
          .map((show) => Show.fromJson(show as Map<String, dynamic>))
          .toList();
    } else {
      throw Exception('Failed to load shows from API');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('Tickets Dashboard'),
        backgroundColor: Colors.white,
      ),
      body: FutureBuilder<List<Show>>(
        future: _fetchShows(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          } else if (snapshot.hasData) {
            return ListView.builder(
              itemCount: snapshot.data?.length ?? 0,
              itemBuilder: (context, index) {
                Show show = snapshot.data![index];
                String formattedTime = DateFormat('EEEE, MMMM d, yyyy – h:mm a')
                    .format(show.showTime);

                return Card(
                  color: Colors.blue[50],
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Stack(
                        alignment: Alignment.bottomLeft,
                        children: [
                          Image.network(
                            show.showPhoto,
                            height: 200,
                            fit: BoxFit.cover,
                          ),
                          Container(
                            color: Colors.black.withOpacity(0.5),
                            padding: EdgeInsets.all(10),
                            child: Text(
                              show.showName,
                              style: TextStyle(
                                fontSize: 20,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Padding(
                        padding: EdgeInsets.all(10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Branch: ${show.branchName}',
                                style: TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.bold)),
                            Text('Time: $formattedTime',
                                style: TextStyle(fontSize: 16)),
                          ],
                        ),
                      ),
                      ...show.tickets
                          .map((ticket) => ListTile(
                                title: Text(ticket.userName),
                                subtitle: Text(
                                    'Email: ${ticket.userEmail}\nSeats: ${ticket.seatNumbers.join(', ')}\nPrice: ₪${ticket.price.toStringAsFixed(2)} \nDiscount Description: ${ticket.discountDescription}'),
                              ))
                          .toList(),
                    ],
                  ),
                );
              },
            );
          } else {
            return Center(child: Text("No data found"));
          }
        },
      ),
    );
  }
}
