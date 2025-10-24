import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../globalstate.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/standalone.dart' as tz;

class TicketsApp extends StatefulWidget {
  final String baseUrl;
  final String filmName;
  final String description;
  final String photo;
  final String show_time;
  final List<Map<String, String>> branches;
  final String showId;
  final String rating;
  final String price;

  const TicketsApp({
    Key? key,
    required this.baseUrl,
    required this.filmName,
    required this.description,
    required this.photo,
    required this.show_time,
    required this.branches,
    required this.showId,
    required this.rating,
    required this.price,
  }) : super(key: key);

  @override
  _TicketsState createState() => _TicketsState();
}

class _TicketsState extends State<TicketsApp> {
  String? ticketId;
  String? selectedBranch;
  List<String> branchNames = [];
  String? selectedFilm;
  String? selectedRoom;
  String description = 'Description';

  final ScrollController _scrollController = ScrollController();
  final GlobalKey roomKey = GlobalKey();
  bool showAddToCart = false;
  bool isDescriptionExpanded = false;

  int i = 6; // rows number
  int k = 8; // columns number

  Set<String> bookedSeats = {}; // Set to store booked seat IDs
  Map<String, bool> selectedSeats = {}; // Key is 'A1', 'A2', etc.

  @override
  void initState() {
    super.initState();
    branchNames = widget.branches.map((branch) => branch['name']!).toList();
    if (selectedBranch != null) {
      fetchBookedSeats(
          widget.showId, selectedBranch!); // Fetch booked seats on init
    }
    tz.initializeTimeZones();
  }

  void toggleSeat(String seatId) {
    if (bookedSeats.contains(seatId)) {
      print('Seat $seatId is already booked. No action taken.');
      return; // Prevent toggle if the seat is already booked
    }

    setState(() {
      // If the seat is already in the map, toggle its status; otherwise, add it as selected
      if (selectedSeats.containsKey(seatId)) {
        selectedSeats[seatId] = !selectedSeats[seatId]!;
      } else {
        selectedSeats[seatId] = true;
      }
    });
  }

  void handleBranchSelection(String? newValue) {
    if (newValue != selectedBranch) {
      setState(() {
        selectedBranch = newValue;
        selectedRoom =
            "Default"; // This needs to be set based on actual room selection logic
        showAddToCart = true;
      });
      // Find the branch that matches the selected value
      Map<String, String>? branchDetails = widget.branches.firstWhere(
        (branch) => branch['name'] == newValue,
      );

      if (branchDetails != null) {
        setState(() {
          selectedBranch = newValue;
          selectedRoom = branchDetails[
              'room_number']; // Assuming 'room_number' holds the room ID
          // Proceed to fetch room details using the IDs
          fetchRoomDetails(
              branchDetails['branch_id']!, branchDetails['room_number']!);
        });
      }
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollController.animateTo(
        _scrollController.position.extentTotal,
        duration: Duration(milliseconds: 2000),
        curve: Curves.easeInOut,
      );
    });
  }

  void fetchRoomDetails(String branchId, String roomId) async {
    print(branchId);
    print(roomId);
    var url = Uri.parse('${widget.baseUrl}/branch/$branchId/room/$roomId');
    try {
      var response = await http.get(url);
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        setState(() {
          i = data['rows'];
          k = data['columns'];
        });
        String branchName = widget.branches
            .firstWhere((branch) => branch['branch_id'] == branchId)['name']!;
        fetchBookedSeats(widget.showId,
            branchName); // Fetch booked seats after getting room details
      } else {
        print(
            'Failed to load room details: ${response.statusCode} ${response.body}');
        throw Exception(
            'Failed to load room details: ${response.statusCode} ${response.body}');
      }
    } catch (e) {
      print('Error fetching room details: $e');
    }
  }

  void fetchBookedSeats(String showId, String branchName) async {
    print(
        'Fetching booked seats for show ID: $showId and branch name: $branchName');

    var url = Uri.parse('${widget.baseUrl}/ticket/$showId/$branchName');
    try {
      var response = await http.get(url);
      if (response.statusCode == 200) {
        List<dynamic> bookedSeatsFromServer = jsonDecode(response.body);

        // Print the received data from the database
        print('Data received from database: $bookedSeatsFromServer');

        setState(() {
          bookedSeats.clear(); // Clear previous bookings
          for (var seat in bookedSeatsFromServer) {
            String seatId = seat['seatNumber'].toString();
            bookedSeats.add(seatId); // Add to booked seats
          }
        });
      } else {
        print(
            'Failed to fetch booked seats: ${response.statusCode} ${response.body}');
      }
    } catch (e) {
      print('Error fetching booked seats: $e');
    }
  }

  void bookTickets(
      String show_id, String user_id, Map<String, bool> selectedSeats) async {
    print(show_id);
    print(user_id);

    try {
      var uri = Uri.parse('${widget.baseUrl}/ticket/$show_id/$user_id');
      var requestBody = jsonEncode({
        'seat_number': selectedSeats.entries
            .map((entry) => {'seatNumber': entry.key, 'isBooked': entry.value})
            .toList(),
        'branch_id': selectedBranch,
      });

      print(requestBody);

      var headers = {
        'Content-Type': 'application/json',
      };
      var response = await http.post(uri, headers: headers, body: requestBody);

      if (response.statusCode == 201) {
        var responseData = jsonDecode(response.body);
        ticketId = responseData['_id'];
        print('Success: Tickets booked successfully');
        _showDialog('Success', 'Tickets booked successfully');
        setState(() {
          selectedSeats.keys.forEach((key) {
            selectedSeats[key] = true; // Update all selected seats to booked
            bookedSeats.add(key); // Add to booked seats
          });
        });
        if (selectedBranch != null) {
          fetchBookedSeats(widget.showId,
              selectedBranch!); // Fetch booked seats using the new ticket ID
        }
      } else {
        print('Error: Failed to book tickets: ${response.body}');
        _showDialog('Error', 'Failed to book tickets: ${response.body}');
      }
    } catch (e, stacktrace) {
      print("An unexpected error occurred: $e");
      print("Stack Trace: $stacktrace");
      _showDialog(
          'Error', 'An unexpected error occurred. Please try again later.');
    }
  }

  void _showDialog(String title, String content) {
    if (mounted) {
      // Ensure the widget is still part of the tree
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text(title),
            content: Text(content),
            actions: <Widget>[
              TextButton(
                child: Text('OK'),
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

  // Utility function to get a summary of selected seats
  String getSelectedSeatsSummary() {
    List<String> seats = selectedSeats.entries
        .where((entry) => entry.value)
        .map((entry) => entry.key)
        .toList();
    return seats.join(", ");
  }

// Function to show the confirmation dialog
  void showConfirmationDialog() {
    showDialog(
      context: context,
      barrierDismissible:
          false, // Prevents closing the dialog by tapping outside it
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.0)), // Rounded corners
          title: ListTile(
            leading:
                Icon(Icons.confirmation_num_outlined, color: Colors.blueAccent),
            title: Text('Confirm Your Booking',
                style: TextStyle(color: Colors.blueAccent)),
            contentPadding: EdgeInsets.all(0),
          ),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                ListTile(
                  leading: Icon(Icons.movie, color: Colors.blueGrey),
                  title: Text('Film',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(widget.filmName),
                ),
                ListTile(
                  leading: Icon(Icons.access_time, color: Colors.blueGrey),
                  title: Text('Show Time',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(DateFormat('EEEE, MMMM d ')
                      .format(DateTime.parse(widget.show_time))),
                ),
                ListTile(
                  leading: Icon(Icons.location_on, color: Colors.blueGrey),
                  title: Text('Branch',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(selectedBranch ?? 'Not selected'),
                ),
                ListTile(
                  leading: Icon(Icons.event_seat, color: Colors.blueGrey),
                  title: Text('Selected Seats',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(getSelectedSeatsSummary()),
                ),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: Text('Cancel', style: TextStyle(color: Colors.grey)),
              onPressed: () => Navigator.of(context).pop(),
            ),
            TextButton(
              child: Text('Confirm', style: TextStyle(color: Colors.blue)),
              onPressed: () {
                // processBooking();
                String userId =
                    Provider.of<GlobalState>(context, listen: false).id;
                bookTickets(
                    widget.showId, userId, selectedSeats.cast<String, bool>());
                Navigator.of(context).pop();

                // Close the dialog
                // Handle the booking process with a loading indicator
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    DateTime parsedDateTime = DateTime.parse(widget.show_time);
    final palestineLocation = tz.getLocation('Asia/Gaza');
    tz.TZDateTime palestineDateTime =
        tz.TZDateTime.from(parsedDateTime, palestineLocation);
    String formattedDate = DateFormat('EEEE, MMMM d').format(palestineDateTime);
    String formattedTime = DateFormat('jm').format(palestineDateTime);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        toolbarHeight: 35,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.blue,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        controller: _scrollController,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  widget.photo,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Text(
                widget.filmName,
                style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Montserrat'),
              ),
            ),
            InkWell(
              onTap: () {
                setState(() {
                  isDescriptionExpanded = !isDescriptionExpanded;
                });
              },
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
                child: AnimatedCrossFade(
                  firstChild: Text(
                    '${widget.description.split(" ").take(10).join(" ")}...',
                    style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[800],
                        fontFamily: 'OpenSans'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  secondChild: Text(
                    widget.description,
                    style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[800],
                        fontFamily: 'OpenSans'),
                  ),
                  crossFadeState: isDescriptionExpanded
                      ? CrossFadeState.showSecond
                      : CrossFadeState.showFirst,
                  duration: Duration(milliseconds: 200),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Row(
                children: [
                  Icon(Icons.calendar_today, color: Colors.blue),
                  SizedBox(width: 8),
                  Text(
                    formattedDate,
                    style: TextStyle(
                        fontSize: 18,
                        color: Colors.grey[700],
                        fontFamily: 'OpenSans'),
                  ),
                  Spacer(),
                  Icon(Icons.access_time, color: Colors.blue),
                  SizedBox(width: 8),
                  Text(
                    formattedTime,
                    style: TextStyle(
                        fontSize: 18,
                        color: Colors.grey[700],
                        fontFamily: 'OpenSans'),
                  ),
                ],
              ),
            ),
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8),
              child: Row(
                children: [
                  Icon(Icons.money, color: Colors.blue),
                  SizedBox(width: 1),
                  Text(
                    'Ticket Price: ${widget.price} ₪',
                    style: TextStyle(
                        fontSize: 18,
                        color: Colors.grey[700],
                        fontFamily: 'OpenSans'),
                  ),
                  Spacer(),
                  Icon(Icons.star_border, color: Colors.blue),
                  SizedBox(width: 1),
                  Text(
                    'Rating: ${widget.rating} ',
                    style: TextStyle(
                        fontSize: 18,
                        color: Colors.grey[700],
                        fontFamily: 'OpenSans'),
                  )
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: DropdownButton<String>(
                hint: Text('Select a Branch'),
                value: selectedBranch,
                onChanged: handleBranchSelection,
                items:
                    branchNames.map<DropdownMenuItem<String>>((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                isExpanded: true,
                underline: Container(
                  height: 2,
                  color: Colors.blue,
                ),
              ),
            ),
            Visibility(
              visible: selectedRoom != null,
              child: Container(
                padding: EdgeInsets.only(top: 15),
                child: Column(
                  children: [
                    Image.asset("images/screen.jpeg", width: 200),
                    Column(children: _buildRows()),
                  ],
                ),
              ),
            ),
            SizedBox(height: 15),
            Visibility(
              visible: showAddToCart,
              child: Center(
                child: ElevatedButton.icon(
                  icon: Icon(Icons.library_add_check_outlined),
                  label: Text('Book Now'),
                  onPressed: () {
                    if (selectedSeats.values.any((selected) => selected)) {
                      showConfirmationDialog();
                    } else {
                      showDialog(
                        context: context,
                        builder: (BuildContext context) {
                          return AlertDialog(
                            title: Text('Error'),
                            content: Text('Please select at least one seat.'),
                            actions: <Widget>[
                              TextButton(
                                child: Text('OK'),
                                onPressed: () => Navigator.of(context).pop(),
                              ),
                            ],
                          );
                        },
                      );
                    }
                  },
                  style: ButtonStyle(
                    backgroundColor:
                        MaterialStateProperty.all<Color>(Colors.blue),
                    foregroundColor:
                        MaterialStateProperty.all<Color>(Colors.white),
                  ),
                ),
              ),
            ),
            SizedBox(height: 15),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildRows() {
    List<Widget> rows = [];
    for (int rowIndex = 0; rowIndex < i; rowIndex++) {
      // Add letter before each row
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 15, // Adjust width for the letter spacing
                    child: Text(
                      String.fromCharCode(
                          65 + rowIndex), // Convert rowIndex to a letter
                      style: TextStyle(fontSize: 20),
                    ),
                  ),
                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment.center, // Align to the start
                    children: _buildButtons(rowIndex),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
      if (rowIndex < (i - 1)) {
        // Add SizedBox between rows, but not after the last one
        rows.add(
          SizedBox(
            height: 10,
          ),
        );
      }
    }

    // Add numbers below columns
    rows.add(
      Row(
        children: [
          SizedBox(width: 15), // Align with letter spacing
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center, // Align to the start
              children: _buildColumnNumbers(),
            ),
          ),
        ],
      ),
    );

    return rows;
  }

  List<Widget> _buildButtons(int rowIndex) {
    List<Widget> buttons = [];
    String rowLetter =
        String.fromCharCode(65 + rowIndex); // Convert rowIndex to row letter

    for (int columnIndex = 1; columnIndex <= k; columnIndex++) {
      String seatId = '$rowLetter$columnIndex';
      bool isBooked = bookedSeats.contains(seatId);
      bool isSelected = selectedSeats[seatId] ?? false;

      buttons.add(
        Container(
          width: 30,
          height: 35,
          child: IconButton(
            onPressed: isBooked
                ? null
                : () {
                    toggleSeat(seatId);
                    setState(() {
                      showAddToCart = true;
                    });
                  },
            icon: Icon(Icons.chair_outlined),
            color: isBooked
                ? Colors.blue
                : isSelected
                    ? Colors.red
                    : Colors.grey,
            disabledColor: Colors.blue, // Ensure disabled color is blue
            iconSize: 24.0,
          ),
        ),
      );

      if (columnIndex < k) {
        buttons.add(SizedBox(width: 5));
        if (columnIndex == k / 2) {
          buttons.add(SizedBox(width: 25));
        }
      }
    }
    return buttons;
  }

  List<Widget> _buildColumnNumbers() {
    List<Widget> columnNumbers = [];
    for (int j = 1; j <= k; j++) {
      columnNumbers.add(
        Container(
          width: 30,
          alignment: Alignment.center,
          child: Text(
            '$j',
            style: TextStyle(fontSize: 20),
          ),
        ),
      );
      if (j < k) {
        columnNumbers.add(
          SizedBox(
            width: 5,
          ),
        );
        if (j == k / 2) {
          columnNumbers.add(
            SizedBox(
              width: 25,
            ),
          );
        }
      }
    }
    return columnNumbers;
  }
}
