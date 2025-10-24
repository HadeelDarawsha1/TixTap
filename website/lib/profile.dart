import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:test_1/nav.dart';
import 'package:test_1/rsestpass.dart';
import 'globalstate.dart';

class ProfilePage extends StatefulWidget {
  @override
  _ProfilePageState createState() => _ProfilePageState();
}

class GenderSelection extends StatefulWidget {
  final String initialGender;
  final Function(String) onGenderChanged;

  GenderSelection(
      {Key? key, required this.initialGender, required this.onGenderChanged})
      : super(key: key);

  @override
  _GenderSelectionState createState() => _GenderSelectionState();
}

class _GenderSelectionState extends State<GenderSelection> {
  late String _gender;

  @override
  void initState() {
    super.initState();
    _gender = widget.initialGender;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        CheckboxListTile(
          title: Text("Male"),
          value: _gender == "Male",
          onChanged: (bool? value) {
            if (value == true) {
              setState(() {
                _gender = "Male";
              });
              widget.onGenderChanged(_gender);
            }
          },
        ),
        CheckboxListTile(
          title: Text("Female"),
          value: _gender == "Female",
          onChanged: (bool? value) {
            if (value == true) {
              setState(() {
                _gender = "Female";
              });
              widget.onGenderChanged(_gender);
            }
          },
        ),
        CheckboxListTile(
          title: Text("Not Specified"),
          value: _gender == "",
          onChanged: (bool? value) {
            if (value == true) {
              setState(() {
                _gender = "";
              });
              widget.onGenderChanged(_gender);
            }
          },
        ),
      ],
    );
  }
}

class _ProfilePageState extends State<ProfilePage> {
  TextEditingController firstNameController = TextEditingController();
  TextEditingController lastNameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController usernameController = TextEditingController();
  String gender = ''; // Gender selection state
  File? _selectedImage;

  @override
  void initState() {
    super.initState();
    fetchInitialData();
  }

  Future<void> fetchInitialData() async {
    final globalState = Provider.of<GlobalState>(context, listen: false);
    firstNameController.text = globalState.firstName;
    lastNameController.text = globalState.lastName;
    emailController.text = globalState.email;
    usernameController.text = globalState.username;
    gender = globalState.gender;
    if (globalState.profilepicture != null &&
        globalState.profilepicture!.isNotEmpty) {
      _selectedImage = File('userimages/${globalState.profilepicture}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final globalState = Provider.of<GlobalState>(context);
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text("Edit Profile"),
        leading: Builder(
          builder: (BuildContext context) {
            return IconButton(
              icon: Icon(Icons.arrow_back),
              onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (context) => CinemaAdminHomePage()),
                (Route<dynamic> route) => false,
              ),
            );
          },
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: buildProfileCard(globalState),
              ),
              SizedBox(width: 20),
              Expanded(
                child: buildDetailsCard(globalState),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildProfileCard(GlobalState globalState) {
    return Card(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8.0),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(height: 20),
          Container(
            width: 350,
            height: 420,
            child: AspectRatio(
              aspectRatio: 1 / 1,
              child: Stack(
                alignment: Alignment.bottomRight,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      image: DecorationImage(
                        fit: BoxFit.cover,
                        image: AssetImage(
                            'userimages/${globalState.profilepicture}'),
                      ),
                    ),
                  ),
                  CircleAvatar(
                    backgroundColor: Colors.blue.withOpacity(0.2),
                    child: IconButton(
                      icon: Icon(Icons.edit, color: Colors.black),
                      onPressed: () {
                        _pickImage(globalState.id);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget buildDetailsCard(GlobalState globalState) {
    return Card(
      color: Colors.white,
      child: Column(
        children: [
          ListTile(
            trailing: IconButton(
              icon: Icon(Icons.edit),
              onPressed: () => editProfile(context),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(20.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                userInfoTile("First Name", globalState.firstName),
                userInfoTile("Last Name", globalState.lastName),
                userInfoTile("Email", globalState.email),
                userInfoTile("Username", globalState.username),
                userInfoTile("Gender", globalState.gender),
                Divider(),
                createButton("Change Password", Icons.lock_outline, Colors.blue,
                    context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget userInfoTile(String label, String value) {
    return ListTile(
      title: Text(label),
      subtitle: Text(value),
    );
  }

  Widget createButton(
      String text, IconData icon, Color color, BuildContext context) {
    return ElevatedButton.icon(
      icon: Icon(icon, color: Colors.white),
      label: Text(text),
      style: ElevatedButton.styleFrom(
        foregroundColor: Colors.white,
        backgroundColor: color,
        textStyle: TextStyle(fontWeight: FontWeight.bold),
        padding: EdgeInsets.symmetric(vertical: 12.0, horizontal: 24.0),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(30.0)),
      ),
      onPressed: () {
        Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) =>
                    ResetPassPage(email: emailController.text)));
      },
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
    var uri = Uri.parse("http://localhost:3000/users/$userId/photo");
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
          title: Text('Photo Uploaded'),
          content: Text('The photo was uploaded successfully.'),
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

  void editProfile(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Edit your information'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                buildTextField(firstNameController, 'First Name'),
                buildTextField(lastNameController, 'Last Name'),
                buildTextField(emailController, 'Email'),
                buildTextField(usernameController, 'Username'),
                GenderSelection(
                  initialGender: gender,
                  onGenderChanged: (newGender) {
                    setState(() {
                      gender = newGender;
                    });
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
                saveProfileChanges(context);
              },
            ),
          ],
        );
      },
    );
  }

  Widget buildTextField(TextEditingController controller, String hintText) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(hintText: hintText),
    );
  }

  void saveProfileChanges(BuildContext context) async {
    final globalState = Provider.of<GlobalState>(context, listen: false);
    var url = Uri.parse('http://localhost:3000/users/${globalState.id}');
    var response = await http.put(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'firstName': firstNameController.text,
        'lastName': lastNameController.text,
        'email': emailController.text,
        'username': usernameController.text,
        'gender': gender, // Include gender in the update
      }),
    );

    if (response.statusCode == 200) {
      globalState.updateUserDetails(
          firstNameController.text,
          lastNameController.text,
          emailController.text,
          usernameController.text,
          gender // Update global state with gender
          );
      Navigator.of(context).pop();
    } else {
      print('Failed to save. Status: ${response.statusCode}');
    }
  }
}
