import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../globalstate.dart'; // Ensure this path is correct

class SpecificTicket extends StatefulWidget {
  final String baseUrl;
  SpecificTicket({Key? key, required this.baseUrl}) : super(key: key);

  @override
  _SpecificTicketState createState() => _SpecificTicketState();
}

class _SpecificTicketState extends State<SpecificTicket> {
  late Future<List<dynamic>> _specificTickets;
  String? userId;

  @override
  void initState() {
    super.initState();
    userId = Provider.of<GlobalState>(context, listen: false).id;
    _specificTickets = fetchSpecificTickets();
  }

  Future<List<dynamic>> fetchSpecificTickets() async {
    final response = await http
        .get(Uri.parse('${widget.baseUrl}/zft/booked-halls?userId=$userId'));
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load specific tickets');
    }
  }

  Future<void> deleteSpecificTicket(String ticketId) async {
    final response =
        await http.delete(Uri.parse('${widget.baseUrl}/zft/$ticketId'));

    if (response.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Specific booking deleted successfully.")));
      setState(() {
        _specificTickets = fetchSpecificTickets(); // Refresh the tickets list
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to delete specific booking")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      /*
      appBar: AppBar(
        title: Text('Specific Tickets'),
        backgroundColor: Colors.deepPurple, // Enhanced AppBar Color
      ),
      */
      body: FutureBuilder<List<dynamic>>(
        future: _specificTickets,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
                child: Text('No specific tickets found.',
                    style: TextStyle(color: Colors.black)));
          }
          if (snapshot.data!.isEmpty) {
            return Center(
                child: Text('No specific tickets found.',
                    style: TextStyle(fontSize: 16)));
          }

          return ListView.builder(
            itemCount: snapshot.data?.length ?? 0,
            itemBuilder: (context, index) {
              var ticket = snapshot.data![index];
              return buildTicketCard(ticket);
            },
          );
        },
      ),
    );
  }

  Widget buildTicketCard(dynamic ticket) {
    DateTime createdAt = DateTime.parse(ticket['createdAt'])
        .toUtc(); // Ensure it's in UTC first if not already
    DateTime localCreatedAt = createdAt.add(const Duration(
        hours: 3)); // Adjusting for UTC+3 (considering daylight saving)
    String formattedDate =
        DateFormat('yyyy-MM-dd – kk:mm').format(localCreatedAt);

    return Card(
      elevation: 8,
      margin: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10)), // Rounded corners for Card
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        leading: Icon(Icons.event_seat,
            size: 40, color: Colors.blue), // Icon for visual appeal
        title: Text(ticket['title'],
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 5),
            Text('Type: ${ticket['type']}',
                style: TextStyle(color: Colors.grey[600])),
            Text('Description: ${ticket['description']}'),
            ...ticket['pricingDetails'].map<Widget>((detail) {
              return Text(
                  'Price: \$${detail['price']} - ${detail['discountDescription']}',
                  style: TextStyle(fontSize: 14));
            }).toList(),
            Text('Booked on: $formattedDate',
                style: TextStyle(fontSize: 14, color: Colors.grey[800])),
          ],
        ),
        trailing: IconButton(
          icon: Icon(Icons.delete, color: Colors.red),
          onPressed: () => deleteSpecificTicket(ticket['_id']),
        ),
      ),
    );
  }
}
