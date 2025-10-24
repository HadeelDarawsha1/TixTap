import 'package:flutter/material.dart';
//import 'package:test_1/user/signup.dart';
//import 'package:test_1/server/models/user'; 

class GlobalState extends ChangeNotifier {
  String _username = '';
  String _id = '';
  String _email = '';
  String _firstName='';
  String _lastName='';
  String _profilepicture='';
  String _gender='';

  String get username => _username;
  String get id => _id;
  String get email => _email;
  String get firstName => _firstName;
  String get lastName => _lastName;
  String get profilepicture => _profilepicture;
  String get gender => _gender;


  

  void addToState({
    String? username,
    String? email,
    String? id,
    String? firstName,
    String? lastName,
    String? profilepicture,
    String? gender,



    
    
  }) {
    _username = username ?? '';
    _email = email ?? '';
    _id = id ?? '';
    _firstName= firstName ?? '';
    _lastName= lastName ?? '';
    _profilepicture = profilepicture ?? '';
    _gender = gender ?? '';


  

    notifyListeners();
  }

  void updateUserDetails(String newFirstName, String newLastName, String newEmail, String newUsername,String newgender) {
    _firstName = newFirstName;
    _lastName = newLastName;
    _email = newEmail;
    _username = newUsername;
     _gender = newgender;



    // Notify all listening widgets that the state has updated so they can rebuild with new data
    notifyListeners();
  }

   void updateUserPhoto(String newFirstName, String newLastName, String newEmail, String newUsername,String img) {
    _firstName = newFirstName;
    _lastName = newLastName;
    _email = newEmail;
    _username = newUsername;
    _profilepicture=img;


    // Notify all listening widgets that the state has updated so they can rebuild with new data
    notifyListeners();
  }




}