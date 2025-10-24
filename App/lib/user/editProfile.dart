import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_application_1/user/methods.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../globalstate.dart'; // Ensure this path is correct

class EditProfile extends StatefulWidget {
  final String baseUrl;

  const EditProfile({Key? key, required this.baseUrl}) : super(key: key);

  @override
  _EditProfileState createState() => _EditProfileState();
}

class _EditProfileState extends State<EditProfile> {
  late TextEditingController firstNameController;
  late TextEditingController lastNameController;
  late TextEditingController emailController;
  late TextEditingController usernameController;
  String gender = 'Not Specified'; // Default gender
  String? _profileImage;
  File? _selectedImage;

  @override
  void initState() {
    super.initState();
    var globalState = Provider.of<GlobalState>(context, listen: false);
    firstNameController = TextEditingController(text: globalState.firstName);
    lastNameController = TextEditingController(text: globalState.lastName);
    emailController = TextEditingController(text: globalState.email);
    usernameController = TextEditingController(text: globalState.username);
    gender = globalState.gender ?? 'Not Specified';

    // Load profile image if available
    if (globalState.profilepicture != null &&
        globalState.profilepicture!.isNotEmpty) {
      _profileImage = ('userimages/${globalState.profilepicture}');
    }
    if (globalState.profilepicture != null &&
        globalState.profilepicture!.isNotEmpty) {
      _selectedImage = File('userimages/${globalState.profilepicture}');
    }
  }

  @override
  Widget build(BuildContext context) {
    List<DropdownMenuItem<String>> genderItems = [
      DropdownMenuItem(value: 'Male', child: Text('Male')),
      DropdownMenuItem(value: 'Female', child: Text('Female')),
      DropdownMenuItem(value: 'Not Specified', child: Text('Not Specified')),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text("Edit Profile"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Center(
              child: Stack(
                children: <Widget>[
                  CircleAvatar(
                    radius: 80,
                    backgroundImage: AssetImage(
                        "userimages/${Provider.of<GlobalState>(context, listen: false).profilepicture}"),
                    backgroundColor: Colors.grey[200],
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: IconButton(
                      icon: Icon(Icons.edit, color: Colors.blue, size: 30),
                      onPressed: () {
                        // _pickImage();
                        _pickImage(
                            Provider.of<GlobalState>(context, listen: false)
                                .id);
                      },
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20),
            Card(
              elevation: 5,
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    TextField(
                      controller: firstNameController,
                      decoration: InputDecoration(
                        labelText: 'First Name',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    SizedBox(height: 10),
                    TextField(
                      controller: lastNameController,
                      decoration: InputDecoration(
                        labelText: 'Last Name',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    SizedBox(height: 10),
                    TextField(
                      controller: emailController,
                      decoration: InputDecoration(
                        labelText: 'Email',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    SizedBox(height: 10),
                    TextField(
                      controller: usernameController,
                      decoration: InputDecoration(
                        labelText: 'Username',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    SizedBox(height: 20),
                    DropdownButton<String>(
                      value: gender,
                      items: genderItems,
                      onChanged: (String? newValue) {
                        if (newValue != null) {
                          setState(() {
                            newValue;
                            gender = newValue;
                          });
                        }
                      },
                      underline: Container(
                        height: 2,
                        color: Colors.blue,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => saveProfileChanges(),
              child: Text('Save Changes'),
              style: ElevatedButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: Colors.blue,
              ),
            ),
          ],
        ),
      ),
    );
  }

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

  Future<void> _uploadPhotoBytes(
      List<int> bytes, String userId, String imageName) async {
    print(userId);
    var uri = Uri.parse("${widget.baseUrl}/users/$userId/photo");
    var request = http.MultipartRequest('PUT', uri);

    request.files.add(http.MultipartFile.fromBytes(
      'profilepicture',
      bytes,
      filename: imageName,
    ));

    var response = await request.send();

    if (response.statusCode == 200) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          backgroundColor: Colors.white,
          title: Center(child: Text('Photo Uploaded')),
          content: ListTile(
            contentPadding: EdgeInsets.all(0),
            title: Text('The photo was uploaded successfully.'),
            leading: Icon(Icons.check, color: Colors.blueAccent),
          ),
          actions: [
            TextButton(
              child: Text('OK'),
              onPressed: () {
                final globalState =
                    Provider.of<GlobalState>(context, listen: false);
                globalState.updateUserPhoto(
                    globalState.firstName,
                    globalState.lastName,
                    globalState.email,
                    globalState.username,
                    imageName);
                changeUserProfileImage(imageName);
                Navigator.of(context).pop();
                setState(() {});
                // Navigator.of(context).pop();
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
  }

  void saveProfileChanges() async {
    final globalState = Provider.of<GlobalState>(context, listen: false);
    var url = Uri.parse('${widget.baseUrl}/users/${globalState.id}');
    var response = await http.put(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'firstName': firstNameController.text,
        'lastName': lastNameController.text,
        'email': emailController.text,
        'username': usernameController.text,
        'gender': gender,
      }),
    );

    if (response.statusCode == 200) {
      updateEmail(emailController.text);
      updateName(emailController.text);

      final updatedUser = jsonDecode(response.body);
      globalState.updateUserDetails(
        updatedUser['firstName'],
        updatedUser['lastName'],
        updatedUser['email'],
        updatedUser['username'],
        updatedUser['gender'],
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Profile updated successfully!')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text('Failed to update profile. Status: ${response.statusCode}'),
        ),
      );
    }
  }

  @override
  void dispose() {
    firstNameController.clear();
    lastNameController.clear();
    emailController.clear();
    usernameController.clear();
    super.dispose();
  }
}
