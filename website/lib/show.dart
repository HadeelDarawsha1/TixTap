import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart'; // For date formatting
import 'package:http_parser/http_parser.dart'; // For MediaType

import 'films.dart';
import 'globalstate.dart';
import 'postActions.dart';
import 'package:provider/provider.dart';

class CinemaAdminApp extends StatelessWidget {
  final String filimId; // Add this line to accept a string parameter.

  // Add {required this.adminName} to the constructor.
  CinemaAdminApp({required this.filimId});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'TixTap',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        primaryColor: Colors.white,
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: AppBarTheme(
          elevation: 0,
          iconTheme: IconThemeData(color: Colors.white),
        ),
        textTheme: TextTheme(
          titleLarge: TextStyle(color: Colors.white, fontSize: 20),
          bodyMedium: TextStyle(color: Colors.black),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(),
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.blue[300]!),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.white),
          ),
        ),
      ),
      home:
          AdminHomePage(filimId: filimId), // Pass the adminName to the HomePage
    );
  }
}

class AdminHomePage extends StatelessWidget {
  final String filimId; // Add this line to accept the string parameter.

  // Add {required this.adminName} to the constructor.
  AdminHomePage({required this.filimId});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('Manage Shows'),
        backgroundColor: Colors.white,
        leading: IconButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => FilmList(),
                // MaterialPageRoute(builder: (context) => SignupPage()),
              ),
            );
          },
          icon: Icon(Icons.arrow_back),
          color: Colors.black,
        ),
      ),
      body: AddMoviePage(filmId: filimId),
    );
  }
}

class AddMoviePage extends StatefulWidget {
  final String filmId; // Store the filmId passed from AdminHomePage

  AddMoviePage({Key? key, required this.filmId}) : super(key: key);

  @override
  _AddMoviePageState createState() => _AddMoviePageState();
}

class _AddMoviePageState extends State<AddMoviePage> {
  TextEditingController filmIdController = TextEditingController();
  TextEditingController branchIdController = TextEditingController();
  TextEditingController roomNumberController = TextEditingController();
  TextEditingController priceController = TextEditingController();
  TextEditingController descriptionController =
      TextEditingController(); // Controller for description

  File? _selectedImage;
  String? showId;
  List<Map<String, dynamic>> films = [];
  List<Map<String, dynamic>> branches = [];
  List<Map<String, dynamic>> roomIDs = [];
  DateTime selectedDate = DateTime.now();
  TimeOfDay selectedTime = TimeOfDay.now();

  List<Map<String, dynamic>> selectedBranches = [];

  //get filimId => filimId;

  @override
  void initState() {
    super.initState();
    // fetchFilmIDs();
    fetchBranchIDs();
  }

  void addBranchWithRoom(String branchId, String roomNumber) {
    setState(() {
      selectedBranches.add({'branch_id': branchId, 'room_number': roomNumber});
    });
  }

/*
  Future<void> fetchFilmIDs() async {
    var url = Uri.parse('http://localhost:3000/film');
    var response = await http.get(url);
    if (response.statusCode == 200) {
      var data = jsonDecode(response.body) as List;
      setState(() {
        films = data.map((film) => {"id": film['_id'], "title": film['title']}).toList();
      });
    } else {
      print('Failed to load films. Status: ${response.statusCode}');
    }
  }
  */

  Future<void> fetchBranchIDs() async {
    var url = Uri.parse('http://localhost:3000/branch');
    var response = await http.get(url);
    if (response.statusCode == 200) {
      var data = jsonDecode(response.body) as List;
      setState(() {
        branches = data
            .map((branch) => {
                  "id": branch['_id'],
                  "name": branch['name'],
                  "isSelected": false // Ensure this is initialized properly
                })
            .toList();
      });
    } else {
      print('Failed to load branches. Status: ${response.statusCode}');
    }
  }

  Future<void> selectDateAndTime(BuildContext context) async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (pickedDate != null) {
      final TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: selectedTime,
      );
      if (pickedTime != null) {
        setState(() {
          selectedDate = pickedDate;
          selectedTime = pickedTime;
        });
      }
    }
  }

  Future<void> createShow() async {
    String userId = Provider.of<GlobalState>(context, listen: false).id;

    try {
      var uri = Uri.parse("http://localhost:3000/show");
      var formattedDateTime = DateTime(
        selectedDate.year,
        selectedDate.month,
        selectedDate.day,
        selectedTime.hour,
        selectedTime.minute,
      ).toUtc().toIso8601String();

      var requestPayload = {
        'film_id': widget.filmId,
        'branches': selectedBranches
            .map((branch) => {
                  'branch_id': branch['branch_id'],
                  'room_number': branch['room_number']
                })
            .toList(),
        'show_time': formattedDateTime,
        'price': priceController.text,
        // 'description': descriptionController.text,
      };

      var headers = {'Content-Type': 'application/json'};

      print("Sending request...");
      var response = await http.post(
        uri,
        headers: headers,
        body: jsonEncode(requestPayload),
      );

      if (response.statusCode == 201) {
        var responseJson = jsonDecode(response.body);
        await postAdminAction(userId, "Add new Show");
        setState(() {
          showId = responseJson['_id'];
          print("Show created successfully. Show ID: $showId");
        });
        // If a photo needs to be uploaded after successfully creating the show

        _showUploadPhotoDialog();
      } else {
        print(
            "Failed to add show. Status: ${response.statusCode}, Response: ${response.body}");
      }
    } catch (e, stacktrace) {
      print("An error occurred: $e");
      print("Stack Trace: $stacktrace");
    }
  }

  Future<void> _showUploadPhotoDialog() async {
    // Show dialog asking if the user wants to upload a photo
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text('Show'),
          content: Text('Show added'),
          actions: <Widget>[
            TextButton(
              child: Text('OK'),
              onPressed: () {
                // Close the dialog
                Navigator.of(dialogContext).pop();
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _showRoomSelectionDialog(
      List<Map<String, dynamic>> rooms, String branchId) async {
    String? selectedRoom = rooms.isNotEmpty ? rooms.first['id'] : null;

    // Display the dialog to select a room
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Select Room'),
          content: DropdownButtonFormField<String>(
            value: selectedRoom,
            onChanged: (newValue) {
              setState(() {
                selectedRoom = newValue;
                addBranchWithRoom(
                    branchId, selectedRoom!); // Add room when changed
              });
              Navigator.of(context).pop(); // Close the dialog here
            },
            items: rooms.map((room) {
              return DropdownMenuItem<String>(
                value: room['id'],
                child: Text(room['number']),
              );
            }).toList(),
            decoration: InputDecoration(
              labelText: 'Select Room',
              border: OutlineInputBorder(),
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  Future<List<Map<String, dynamic>>> fetchRoomNumbers(String branchId) async {
    var url = Uri.parse('http://localhost:3000/branch/$branchId/brooms');
    var response = await http.get(url);
    List<Map<String, dynamic>> roomList = [];

    print('Fetching rooms for branch ID: $branchId from URL: $url');
    print('Received status code: ${response.statusCode}');
    print('Response body: ${response.body}');

    if (response.statusCode == 200) {
      // Decode the JSON response body
      List branchData = jsonDecode(response.body);

      // Find the specific branch with the matching ID
      var branch = branchData.firstWhere((b) => b['_id'] == branchId,
          orElse: () => null);

      if (branch != null && branch.containsKey('rooms')) {
        List rooms = branch['rooms'];
        roomList = rooms.map((room) {
          return {
            "id": room['_id'], // Use '_id' as the identifier for rooms
            "number": room['room_number']
                .toString(), // Ensure the room number is converted to string
            "seat_capacity": room['seat_capacity']
                .toString() // Include seat capacity for additional info if needed
          };
        }).toList();

        print(
            'Parsed room numbers for branch $branchId: ${roomList.map((e) => e['number']).toList()}');
      } else {
        print('No rooms found for branch $branchId.');
      }
    } else {
      print('Failed to load room numbers. Status: ${response.statusCode}');
    }

    return roomList;
  }

/*

  Future<void> fetchRoomNumbers(String branchId) async {
  var url = Uri.parse('http://localhost:3000/branch/$branchId/brooms');
  print('Fetching rooms for branch ID: $branchId from URL: $url'); // Print the URL being accessed

  var response = await http.get(url);
  print('Received status code: ${response.statusCode}'); // Print the status code of the response
  print('Response body: ${response.body}'); // Print the entire response body

  if (response.statusCode == 200) {
    var branches = jsonDecode(response.body);
    var branch = branches.firstWhere(
      (b) => b['_id'] == branchId,
      orElse: () => null
    );

    if (branch != null) {
      List<dynamic> rooms = branch['rooms'];
      List<String> roomNumbers = rooms.map((room) => room['room_number'].toString()).toList();
      print('Parsed room numbers for branch $branchId: $roomNumbers'); // Print the list of room numbers

      setState(() {
        roomIDs = roomNumbers.map((roomNumber) => {"id": roomNumber, "number": roomNumber}).toList();
      });
    } else {
      print('Branch with ID $branchId not found in response.');
    }
  } else {
    print('Failed to load room numbers. Status: ${response.statusCode}'); // Print failure notice if non-200 status
    // Optionally, handle the error more gracefully in the UI
  }
}

*/
/*
 Future<void> _pickImage(String userId) async {
    final ImagePicker _picker = ImagePicker();
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      var bytes = await image.readAsBytes();
      setState(() {
        _selectedImage = File(image.path);
      });
      _uploadPhotoBytes(bytes, userId, image.name);
    }
  }

Future<void> _dialog( bool uploadSuccess, [String errorMessage = '']) async {
  if (uploadSuccess) {
    // Show a dialog when the upload is successful
    await showDialog<void>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text('Photo Uploaded'),
        content: Text('The photo was uploaded successfully.'),
        actions: <Widget>[
          TextButton(
            child: Text('OK'),
            onPressed: () {
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  } else if (errorMessage.isNotEmpty) {
    // Show a different dialog if the upload failed
    await showDialog<void>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text('Upload Failed'),
        content: Text('Failed to upload photo. Error: $errorMessage'),
        actions: [
          TextButton(
            child: Text('OK'),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  } else {
    // Handle unexpected errors
    await showDialog<void>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text('Error'),
        content: Text('An unexpected error occurred while uploading the photo.'),
        actions: [
          TextButton(
            child: Text('OK'),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}

Future<void> _uploadPhotoBytes(List<int> bytes, String showId, String imageName) async {
      var uri = Uri.parse("http://localhost:3000/show/6609d5fdfa77ca86e05bf139/$showId/photo");
  var request = http.MultipartRequest('PUT', uri)
    ..files.add(http.MultipartFile.fromBytes(
      'photo',
      bytes,
      filename: imageName,
    ));

  try {
    var response = await request.send();
    if (response.statusCode == 200) {
      await _dialog(true);  // Call the custom dialog function with success true
    } else {
      await _dialog( false, 'Failed to upload photo.');  // Call with success false and error message
    }
  } catch (e) {
    await _dialog(false, e.toString());  // Handle unexpected errors
  }
}

 */

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.0),
        child: Card(
          color: Colors.blue[50],
          child: Padding(
            padding: EdgeInsets.all(16.0),
            child: Column(
              children: <Widget>[
                /*
              DropdownButtonFormField<String>(
                value: filmIdController.text.isNotEmpty ? filmIdController.text : null,
                onChanged: (newValue) => setState(() => filmIdController.text = newValue!),
                items: films.map((film) {
                  return DropdownMenuItem<String>(
                    value: film['id'],
                    child: Text(film['title']),
                  );
                  
                }).toList(),
                
                decoration: InputDecoration(
                  
                  labelText: 'Select Film',
                  border: OutlineInputBorder(),
                ),
              ),
              */
                SizedBox(height: 20),
                ...branches.map((branch) {
                  return CheckboxListTile(
                    title: Text(branch['name']),
                    value: branch['isSelected'],
                    onChanged: (bool? newValue) async {
                      if (newValue == true) {
                        // Assuming this correctly fetches rooms and shows dialog
                        var rooms = await fetchRoomNumbers(branch['id']);
                        if (rooms.isNotEmpty) {
                          await _showRoomSelectionDialog(rooms, branch['id']);
                        } else {
                          // Handle no rooms available case
                          print("No rooms available for this branch");
                        }
                      }
                      // Update the branch selection state regardless of whether dialog is shown
                      setState(() {
                        branch['isSelected'] = newValue ?? false;
                      });
                    },
                  );
                }).toList(),
                SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Selected Date and Time: ${DateFormat('yyyy-MM-dd HH:mm').format(DateTime(selectedDate.year, selectedDate.month, selectedDate.day, selectedTime.hour, selectedTime.minute))}',
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                    TextButton(
                      onPressed: () => selectDateAndTime(context),
                      child: Text('Change Date/Time',
                          style:
                              TextStyle(decoration: TextDecoration.underline)),
                    ),
                  ],
                ),
                SizedBox(height: 20),
                TextField(
                  controller: priceController,
                  decoration: InputDecoration(
                    labelText: 'Price',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                ),
                SizedBox(height: 20),
                /*
                TextField(
                  controller: descriptionController,
                  decoration: InputDecoration(
                    labelText: 'Description',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.multiline,
                  maxLines: null,
                ),
                */
                SizedBox(height: 20),
                ElevatedButton(
                  onPressed: createShow,
                  child: Text('Create Show'),
                  style: ElevatedButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: Colors.blue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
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
}



