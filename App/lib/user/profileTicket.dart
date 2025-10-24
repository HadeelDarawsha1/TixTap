import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../globalstate.dart'; // Ensure this path is correct
import 'SpeesficTicket.dart';

class ProfileTicket extends StatefulWidget {
  final String baseUrl;
  const ProfileTicket({Key? key, required this.baseUrl}) : super(key: key);

  @override
  _ProfileTicketState createState() => _ProfileTicketState();
}

class _ProfileTicketState extends State<ProfileTicket> {
  late Future<List<dynamic>> _bookings;
  String? userId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    userId = Provider.of<GlobalState>(context, listen: false).id;
    _bookings = fetchBookings();
  }

  Future<List<dynamic>> fetchBookings() async {
    final response =
        await http.get(Uri.parse('${widget.baseUrl}/book/getForUser/$userId'));
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load bookings');
    }
  }

  Future<void> deleteCompleteBooking(String bookingId) async {
    final response = await http
        .delete(Uri.parse('${widget.baseUrl}/book/complete/$bookingId'));

    if (response.statusCode == 200) {
      var data = jsonDecode(response.body);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(
              "Booking deleted successfully. Refund: ₪${data['refundAmount']}")));
      setState(() {
        _bookings = fetchBookings(); // Refresh the bookings list
      });
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Failed to delete booking")));
    }
  }

  Future<void> deleteSnackTicket(String bookingId) async {
    final response = await http
        .delete(Uri.parse('${widget.baseUrl}/book/complete/$bookingId/snack'));

    if (response.statusCode == 200) {
      var data = jsonDecode(response.body);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(
              "Snack deleted successfully. Refund: ₪${data['refundAmount']}, New Total: ₪${data['newTotalPrice']}")));
      setState(() {
        _bookings = fetchBookings(); // Refresh the bookings list
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to delete snack ticket")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2, // Number of tabs
      child: Scaffold(
        appBar: AppBar(
          title: Text('Your Bookings'),
          bottom: TabBar(
            tabs: [
              Tab(text: 'Booking'),
              Tab(text: 'Specific Booking'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            buildBookingsPage(), // For "Booking" tab
            SpecificTicket(
                baseUrl: widget.baseUrl), // Empty for "Specific Booking" tab
          ],
        ),
      ),
    );
  }

  Widget buildBookingsPage() {
    return FutureBuilder<List<dynamic>>(
      future: _bookings,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Center(child: Text('No bookings found.'));
        }

        if (snapshot.data!.isEmpty) {
          return Center(child: Text('No bookings found.'));
        }

        return ListView.builder(
          itemCount: snapshot.data?.length ?? 0,
          itemBuilder: (context, index) {
            var booking = snapshot.data![index];
            return buildBookingCard(context, booking);
          },
        );
      },
    );
  }

  Widget buildBookingCard(BuildContext context, dynamic booking) {
    var ticketInfo = booking['ticket_id'];
    var filmInfo = ticketInfo?['show_id']['film_id'];
    var showTime = ticketInfo != null
        ? DateTime.parse(ticketInfo['show_id']['show_time']).toLocal()
        : null;
    var formattedTime = showTime != null
        ? DateFormat('yyyy-MM-dd – kk:mm').format(showTime)
        : 'No time available';

    return Card(
      color: Colors.blue[50],
      elevation: 10,
      margin: EdgeInsets.all(10),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (ticketInfo != null) ...[
              ListTile(
                leading:
                    Image.network(filmInfo['image'], width: 50, height: 100),
                title: Text(filmInfo['title'],
                    style: TextStyle(color: Colors.black)),
                subtitle: Text('Show Time: $formattedTime',
                    style: TextStyle(color: Colors.black)),
              ),
              Divider(),
              ListTile(
                title: Text('Seat Numbers: ' +
                    ticketInfo['seat_numbers']
                        .map((s) => s['seatNumber'])
                        .join(', ')),
                subtitle: Text('Film Price: ₪${ticketInfo['price']}'),
              ),
              ElevatedButton.icon(
                icon: Icon(Icons.delete_forever, color: Colors.blue),
                label: Text('Delete Complete Booking',
                    style: TextStyle(color: Colors.white)),
                onPressed: () =>
                    deleteCompleteBooking(booking['_id'].toString()),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
              ),
            ] else ...[
              ListTile(
                title: Text('Ticket Details Not Available'),
              ),
            ],
            if (booking['snackticket_id'] != null) ...[
              ...booking['snackticket_id']['sizeQuantities']
                  .map<Widget>((snack) {
                return buildSnackDetail(snack);
              }).toList(),
              ListTile(
                title: Text(
                    'Total Snack Price: ₪${booking['snackticket_id']['total_price']}'),
                trailing: IconButton(
                  icon: Icon(Icons.delete_forever, color: Colors.blue),
                  onPressed: () => deleteSnackTicket(booking['_id'].toString()),
                ),
              ),
            ],
            ListTile(
              title: Text('Total Price: ₪${booking['total_price']}'),
            ),
          ],
        ),
      ),
    );
  }

  void showDeleteConfirmationDialog(
      BuildContext context, String snackTicketId) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Confirm Deletion'),
          content: Text('Are you sure you want to delete this snack?'),
          actions: <Widget>[
            TextButton(
              child: Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
              },
            ),
            TextButton(
              child: Text('Delete', style: TextStyle(color: Colors.red)),
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog before deleting
                deleteSnackTicket(snackTicketId); // Proceed with deletion
              },
            ),
          ],
        );
      },
    );
  }

  Widget buildSnackDetail(dynamic snack) {
    var snackDetail = snack['snack_id'];
    return ListTile(
      leading: Image.asset('snackimages/${snackDetail['photo']}',
          width: 50, height: 50),
      title: Text(
          '${snackDetail['snack_name']} - Size: ${snack['sizes'][0]['size']}'),
      subtitle: Text('Quantity: ${snack['sizes'][0]['quantity']}'),
    );
  }
}
