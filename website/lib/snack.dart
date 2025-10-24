import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:http_parser/http_parser.dart'; // For MediaType

import 'globalstate.dart';
import 'postActions.dart';
import 'package:provider/provider.dart';

class SnackAdminApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SnackTap',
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
      home: AdminHomePage(),
    );
  }
}

class AdminHomePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Manage Snacks'),
        backgroundColor: Colors.white,
        centerTitle: true,
      ),
      body: AddSnackPage(),
    );
  }
}

class AddSnackPage extends StatefulWidget {
  @override
  _AddSnackPageState createState() => _AddSnackPageState();
}

class _AddSnackPageState extends State<AddSnackPage> {
  TextEditingController snackNameController = TextEditingController();
  TextEditingController descriptionController = TextEditingController();
  String? selectedBranchId;
  List<Map<String, dynamic>> branches = [];
  List<Map<String, dynamic>> sizes = [];
  File? _selectedImage;
  String? snackId;

  @override
  void initState() {
    super.initState();
    fetchBranchIDs();
  }

  Future<void> fetchBranchIDs() async {
    var url = Uri.parse('http://localhost:3000/branch');
    var response = await http.get(url);
    if (response.statusCode == 200) {
      var data = jsonDecode(response.body) as List;
      setState(() {
        branches = data
            .map((branch) => {"id": branch['_id'], "name": branch['name']})
            .toList();
        selectedBranchId =
            branches.first['id']; // Default to first branch if not selected
      });
    } else {
      print('Failed to load branches. Status: ${response.statusCode}');
    }
  }

  void addSize() {
    sizes.add({
      'size': 'S', // default value
      'quantity': 1, // default value
      'price': 1.0, // default value
    });
    setState(() {});
  }

  void removeSize(int index) {
    sizes.removeAt(index);
    setState(() {});
  }

  Future<void> addSnack() async {
    String userId = Provider.of<GlobalState>(context, listen: false).id;
    var uri = Uri.parse("http://localhost:3000/snacks");
    var headers = {
      'Content-Type': 'application/json',
    };
    var body = jsonEncode({
      'snack_name': snackNameController.text,
      'branch_id': selectedBranchId!,
      'description': descriptionController.text,
      'sizes': sizes.map((size) {
        return {
          'size': size['size'],
          'quantity': int.tryParse(size['quantity'].toString()) ?? 0,
          'price': double.tryParse(size['price'].toString()) ?? 0.0,
        };
      }).toList(),
    });

    try {
      var response = await http.post(uri, headers: headers, body: body);
      if (response.statusCode == 201) {
        var responseJson =
            jsonDecode(response.body); // Directly decode response.body
        setState(() {
          snackId = responseJson[
              '_id']; // Assume '_id' is correct based on your backend schema
          print("Stored snackId: $snackId");
        });
        print("Snack added successfully");
        _showUploadPhotoDialog(snackId!);
        await postAdminAction(
            userId, "Add new Snack: ${snackNameController.text}");
      } else {
        print(
            "Failed to add snack. Status: ${response.statusCode}, Body: ${response.body}");
      }
    } catch (e) {
      print('Error occurred: $e');
    }
  }

  Future<void> _showUploadPhotoDialog(String snackId) async {
    // Show dialog asking if the user wants to upload a photo
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text('Upload Photo'),
          content: Text('Do you want to upload a photo for this snack now?'),
          actions: <Widget>[
            TextButton(
              child: Text('Yes'),
              onPressed: () {
                // Close the dialog first
                Navigator.of(dialogContext).pop();
                // Then perform further actions, like picking and uploading a photo
                _pickImage(snackId);
              },
            ),
            TextButton(
              child: Text('No'),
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

  Future<void> _pickImage(String snackId) async {
    final ImagePicker _picker = ImagePicker();
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      var bytes = await image.readAsBytes();
      _uploadPhotoBytes(bytes, snackId,
          image.name); // Assuming this function is correctly implemented
    }
  }

  Future<void> _uploadPhotoBytes(
      List<int> bytes, String snackId, String imageName) async {
    var uri = Uri.parse("http://localhost:3000/snacks/$snackId/photo");
    var request = http.MultipartRequest('PUT', uri)
      ..files.add(http.MultipartFile.fromBytes(
        'photo',
        bytes,
        filename: imageName,
      ));

    try {
      var response = await request.send();

      if (response.statusCode == 200) {
        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: Text('Photo Uploaded'),
            content: Text('The photo was uploaded successfully.'),
            actions: <Widget>[
              TextButton(
                child: Text('OK'),
                onPressed: () {
                  setState(() {});
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        );
      } else {
        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: Text('Upload Failed'),
            content: Text('Failed to upload photo.'),
            actions: [
              TextButton(
                child: Text('OK'),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: Text('Error'),
          content: Text('An error occurred while uploading the photo: $e'),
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
                TextField(
                  controller: snackNameController,
                  decoration: InputDecoration(
                    labelText: 'Snack Name',
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: 20),
                DropdownButtonFormField<String>(
                  value: selectedBranchId,
                  onChanged: (newValue) {
                    setState(() {
                      selectedBranchId = newValue;
                    });
                  },
                  items: branches.map((branch) {
                    return DropdownMenuItem<String>(
                      value: branch['id'],
                      child: Text(branch['name']),
                    );
                  }).toList(),
                  decoration: InputDecoration(
                    labelText: 'Select Branch',
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: 20),
                ...sizes.map((size) {
                  int index = sizes.indexOf(size);
                  return Padding(
                    padding:
                        const EdgeInsets.all(8.0), // Adjust padding as needed
                    child: Container(
                      margin: const EdgeInsets.symmetric(
                          vertical: 5.0), // Adjust margin as needed
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              onChanged: (newValue) {
                                size['size'] = newValue;
                              },
                              decoration: InputDecoration(
                                labelText: 'Size (S, M, L)',
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              onChanged: (newValue) {
                                size['quantity'] = int.tryParse(newValue) ?? 1;
                              },
                              decoration: InputDecoration(
                                labelText: 'Quantity',
                                border: OutlineInputBorder(),
                              ),
                              keyboardType: TextInputType.number,
                            ),
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              onChanged: (newValue) {
                                size['price'] =
                                    double.tryParse(newValue) ?? 1.0;
                              },
                              decoration: InputDecoration(
                                labelText: 'Price',
                                border: OutlineInputBorder(),
                              ),
                              keyboardType: TextInputType.numberWithOptions(
                                  decimal: true),
                            ),
                          ),
                          IconButton(
                            onPressed: () => removeSize(index),
                            icon: Icon(Icons.delete),
                            color: Colors.red,
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
                ElevatedButton(
                  onPressed: addSize,
                  child: Text('Add Size'),
                  style: ElevatedButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: Colors.blue,
                  ),
                ),
                SizedBox(height: 20),
                TextField(
                  controller: descriptionController,
                  decoration: InputDecoration(
                    labelText: 'Description',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.multiline,
                  maxLines: null,
                ),
                SizedBox(height: 20),
                ElevatedButton(
                  onPressed: addSnack,
                  child: Text('Add Snack'),
                  style: ElevatedButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: Colors.blue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
                SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
