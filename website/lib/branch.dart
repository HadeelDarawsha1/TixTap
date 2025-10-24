import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'postActions.dart';
import 'globalstate.dart';
import 'package:provider/provider.dart';

class Branch {
  final String id;
  String name;
  String address;
  String phoneNumber;
  List<Map<String, dynamic>> rooms;

  Branch({
    required this.id,
    required this.name,
    required this.address,
    required this.phoneNumber,
    required this.rooms,
  });

  factory Branch.fromJson(Map<String, dynamic> json) {
    return Branch(
      id: json['_id'],
      name: json['name'],
      address: json['address'],
      phoneNumber: json['phoneNumber'],
      rooms: List<Map<String, dynamic>>.from(json['rooms'].map((room) => {
            'room_number': room['room_number'],
            'rows': room['rows'],
            'columns': room['columns']
          })),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'phoneNumber': phoneNumber,
      'rooms': rooms
          .map((room) => {
                'room_number': room['room_number'],
                'rows': room['rows'],
                'columns': room['columns']
              })
          .toList(),
    };
  }
}

class BranchesTab extends StatefulWidget {
  @override
  _BranchesTabState createState() => _BranchesTabState();
}

class _BranchesTabState extends State<BranchesTab> {
  TextEditingController branchNameController = TextEditingController();
  TextEditingController locationController = TextEditingController();
  TextEditingController mobileNumberController = TextEditingController();
  List<Map<String, dynamic>> roomsList =
      []; // Initialize as empty list at the class level

  List<Branch> branches = [];

  @override
  void initState() {
    super.initState();
    fetchBranchIDs();
  }

  void _updateBranch(int index, String name, String address, String phoneNumber,
      List<Map<String, dynamic>> updatedRooms) async {
    String userId = Provider.of<GlobalState>(context, listen: false).id;
    var branchId = branches[index].id;
    var url = Uri.parse('http://localhost:3000/branch/$branchId');
    print("Sending update with data: ${jsonEncode({
          'name': name,
          'address': address,
          'phoneNumber': phoneNumber,
          'rooms': updatedRooms,
        })}"); // This will show exactly what is being sent to the server
    var response = await http.put(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name,
        'address': address,
        'phoneNumber': phoneNumber,
        'rooms': updatedRooms,
      }),
    );

    if (response.statusCode == 200) {
      fetchBranchIDs();
      Navigator.of(context).pop();

      await postAdminAction(userId, "Update Branch: ${name}");
    } else {
      print('Failed to update branch. Status: ${response.statusCode}');
      print(
          'Error body: ${response.body}'); // Check for any error message from the server
    }
  }

  Future<void> fetchBranchIDs() async {
    var url = Uri.parse('http://localhost:3000/branch/all');
    var response = await http.get(url);
    if (response.statusCode == 200) {
      var data = jsonDecode(response.body) as List;
      setState(() {
        branches = data.map((branch) => Branch.fromJson(branch)).toList();
      });
    } else {
      print('Failed to load branches. Status: ${response.statusCode}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: Text('Branch Management'),
          centerTitle: true,
          backgroundColor: Colors.white,
        ),
        body: Padding(
          padding: EdgeInsets.all(16.0),
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: branches.length,
            itemBuilder: (context, index) {
              var branch = branches[index];
              String roomDetails = branch.rooms
                  .map((room) =>
                      'Room ${room['room_number'].toString()}: Rows - ${room['rows'].toString()}, Columns - ${room['columns'].toString()}')
                  .join('\n');

              return Card(
                color: Colors.blue[50],
                child: ListTile(
                  title: Text(branch.name),
                  subtitle: Text(
                    'Location: ${branch.address}\n'
                    'Mobile: ${branch.phoneNumber}\n'
                    'Rooms:\n$roomDetails',
                  ),
                  isThreeLine: true,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: Icon(Icons.edit),
                        onPressed: () => _showEditDialog(index),
                      ),
                      IconButton(
                        icon: Icon(Icons.delete),
                        onPressed: () => _deleteBranch(branch.id),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: Colors.blue[50],
          onPressed: () => _showAddDialog(),
          child: Icon(Icons.add),
          tooltip: 'Add Branch',
        ));
  }

  void _showAddDialog() {
    roomsList = [
      {'room_number': 1, 'rows': 6, 'columns': 6}
    ]; // Reset or initialize room list for new branch

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            backgroundColor: Colors.white,
            title: Text('Add New Branch'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: branchNameController,
                    decoration: InputDecoration(hintText: 'Branch name'),
                  ),
                  TextField(
                    controller: locationController,
                    decoration: InputDecoration(hintText: 'Location'),
                  ),
                  TextField(
                    controller: mobileNumberController,
                    decoration: InputDecoration(hintText: 'Mobile Number'),
                  ),
                  ...List.generate(roomsList.length, (index) {
                    return Row(
                      children: [
                        Expanded(
                          child: TextField(
                            decoration:
                                InputDecoration(hintText: 'Room Number'),
                            controller: TextEditingController(
                                text:
                                    roomsList[index]['room_number'].toString()),
                            readOnly: true,
                          ),
                        ),
                        Expanded(
                          child: TextField(
                            decoration: InputDecoration(hintText: 'Rows'),
                            controller: TextEditingController(
                                text: roomsList[index]['rows'].toString()),
                          ),
                        ),
                        Expanded(
                          child: TextField(
                            decoration: InputDecoration(hintText: 'Columns'),
                            controller: TextEditingController(
                                text: roomsList[index]['columns'].toString()),
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.delete),
                          onPressed: () {
                            setState(() {
                              roomsList.removeAt(index);
                            });
                          },
                        ),
                      ],
                    );
                  }),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        int nextRoomNumber = roomsList.isNotEmpty
                            ? roomsList.last['room_number'] + 1
                            : 1;
                        roomsList.add({
                          'room_number': nextRoomNumber,
                          'rows': 6,
                          'columns': 6
                        }); // Default rows and columns
                      });
                    },
                    child: Text('Add Room'),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                child: Text('Cancel'),
                onPressed: () => Navigator.of(context).pop(),
              ),
              TextButton(
                child: Text('Add'),
                onPressed: () => _addBranch(),
              ),
            ],
          );
        },
      ),
    );
  }

  void _addBranch() async {
    String userId = Provider.of<GlobalState>(context, listen: false).id;
    var url = Uri.parse('http://localhost:3000/branch');
    var response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': branchNameController.text,
        'address': locationController.text,
        'phoneNumber': mobileNumberController.text,
        'rooms': roomsList,
      }),
    );

    if (response.statusCode == 400) {
      print('Failed to add branch. Response: ${response.body}');
    }

    if (response.statusCode == 201) {
      fetchBranchIDs();
      Navigator.of(context).pop();
      await postAdminAction(userId, 'Add New Branch');
    } else {
      print('Failed to add branch. Status: ${response.statusCode}');
    }
  }

  void _deleteBranch(String branchId) async {
    String userId = Provider.of<GlobalState>(context, listen: false).id;
    var url = Uri.parse('http://localhost:3000/branch/$branchId');
    var response = await http.delete(url);
    if (response.statusCode == 200) {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text('Success'),
            content: Text('Branch deleted successfully'),
            actions: <Widget>[
              TextButton(
                child: Text('OK'),
                onPressed: () {
                  Navigator.of(context).pop();
                  fetchBranchIDs();
                  postAdminAction(userId, 'Delete Branch ');
                },
              ),
            ],
          );
        },
      );
    } else {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text('Error'),
            content:
                Text('Failed to delete branch. Status: ${response.statusCode}'),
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

  void _showEditDialog(int index) {
    Branch branch = branches[index];
    TextEditingController nameController =
        TextEditingController(text: branch.name);
    TextEditingController addressController =
        TextEditingController(text: branch.address);
    TextEditingController phoneNumberController =
        TextEditingController(text: branch.phoneNumber);

    List<Map<String, dynamic>> currentRoomsList = List.from(branch.rooms);

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            backgroundColor: Colors.white,
            title: Text('Edit Branch Details'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: InputDecoration(hintText: 'Branch name'),
                  ),
                  TextField(
                    controller: addressController,
                    decoration: InputDecoration(hintText: 'Location'),
                  ),
                  TextField(
                    controller: phoneNumberController,
                    decoration: InputDecoration(hintText: 'Mobile Number'),
                  ),
                  ...List.generate(currentRoomsList.length, (index) {
                    return Row(
                      children: [
                        Expanded(
                          child: TextField(
                            decoration:
                                InputDecoration(hintText: 'Room Number'),
                            controller: TextEditingController(
                                text: currentRoomsList[index]['room_number']
                                    .toString()),
                            readOnly: true,
                          ),
                        ),
                        Expanded(
                          child: TextField(
                            decoration: InputDecoration(hintText: 'Rows'),
                            controller: TextEditingController(
                                text:
                                    currentRoomsList[index]['rows'].toString()),
                          ),
                        ),
                        Expanded(
                          child: TextField(
                            decoration: InputDecoration(hintText: 'Columns'),
                            controller: TextEditingController(
                                text: currentRoomsList[index]['columns']
                                    .toString()),
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.delete),
                          onPressed: () {
                            setState(() {
                              currentRoomsList.removeAt(index);
                            });
                          },
                        ),
                      ],
                    );
                  }),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        int nextRoomNumber = currentRoomsList.isNotEmpty
                            ? currentRoomsList.last['room_number'] + 1
                            : 1;
                        currentRoomsList.add({
                          'room_number': nextRoomNumber,
                          'rows': TextEditingController(
                              text: roomsList[index]['rows']),
                          'columns': TextEditingController(
                              text: roomsList[index]['columns'])
                        }); // Default rows and columns
                      });
                    },
                    child: Text('Add Room'),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                child: Text('Cancel'),
                onPressed: () => Navigator.of(context).pop(),
              ),
              TextButton(
                child: Text('Save'),
                onPressed: () => _updateBranch(
                    index,
                    nameController.text,
                    addressController.text,
                    phoneNumberController.text,
                    currentRoomsList),
              ),
            ],
          );
        },
      ),
    );
    void _showEditDialog(int index) {
      Branch branch = branches[index];
      TextEditingController nameController =
          TextEditingController(text: branch.name);
      TextEditingController addressController =
          TextEditingController(text: branch.address);
      TextEditingController phoneNumberController =
          TextEditingController(text: branch.phoneNumber);

      // Create controllers for rows and columns dynamically based on the current room data
      List<TextEditingController> rowsControllers = [];
      List<TextEditingController> columnsControllers = [];

      // Initialize controllers with current data
      for (var room in branch.rooms) {
        rowsControllers
            .add(TextEditingController(text: room['rows'].toString()));
        columnsControllers
            .add(TextEditingController(text: room['columns'].toString()));
      }

      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text('Edit Branch Details'),
            content: SingleChildScrollView(
              child: Column(
                children: [
                  TextField(
                      controller: nameController,
                      decoration: InputDecoration(hintText: 'Branch name')),
                  TextField(
                      controller: addressController,
                      decoration: InputDecoration(hintText: 'Location')),
                  TextField(
                      controller: phoneNumberController,
                      decoration: InputDecoration(hintText: 'Mobile Number')),
                  ListView.builder(
                    shrinkWrap: true,
                    itemCount: branch.rooms.length,
                    itemBuilder: (context, roomIndex) {
                      return Row(
                        children: [
                          Expanded(
                            child: TextField(
                              decoration:
                                  InputDecoration(hintText: 'Room Number'),
                              controller: TextEditingController(
                                  text: branch.rooms[roomIndex]['room_number']
                                      .toString()),
                              readOnly: true,
                            ),
                          ),
                          Expanded(
                            child: TextField(
                              decoration: InputDecoration(hintText: 'Rows'),
                              controller: rowsControllers[roomIndex],
                              onChanged: (value) {
                                // Update the room detail on change
                                branch.rooms[roomIndex]['rows'] =
                                    int.tryParse(value) ??
                                        branch.rooms[roomIndex]['rows'];
                              },
                            ),
                          ),
                          Expanded(
                            child: TextField(
                              decoration: InputDecoration(hintText: 'Columns'),
                              controller: columnsControllers[roomIndex],
                              onChanged: (value) {
                                // Update the room detail on change
                                branch.rooms[roomIndex]['columns'] =
                                    int.tryParse(value) ??
                                        branch.rooms[roomIndex]['columns'];
                              },
                            ),
                          ),
                          IconButton(
                            icon: Icon(Icons.delete),
                            onPressed: () {
                              // Update state when a room is removed
                              branch.rooms.removeAt(roomIndex);
                              rowsControllers.removeAt(roomIndex);
                              columnsControllers.removeAt(roomIndex);
                            },
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                child: Text('Cancel'),
                onPressed: () => Navigator.of(context).pop(),
              ),
              TextButton(
                child: Text('Save'),
                onPressed: () {
                  // Construct the updated rooms list for the save operation
                  List<Map<String, dynamic>> updatedRooms = [];
                  for (int i = 0; i < branch.rooms.length; i++) {
                    updatedRooms.add({
                      'room_number': branch.rooms[i]['room_number'],
                      'rows': int.parse(rowsControllers[i].text),
                      'columns': int.parse(columnsControllers[i].text)
                    });
                  }
                  _updateBranch(
                      index,
                      nameController.text,
                      addressController.text,
                      phoneNumberController.text,
                      updatedRooms);
                  Navigator.of(context).pop();
                },
              ),
            ],
          );
        },
      );
    }
  }
}
