import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'login.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';

Future<void> createAccount(String name, String email, String password) async {
  FirebaseAuth _auth = FirebaseAuth.instance;
  FirebaseFirestore _firestore = FirebaseFirestore.instance;

  try {
    UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    // Create a new user document in Firestore
    await _firestore.collection('users').doc(userCredential.user!.uid).set({
      'name': name,
      'email': email,
      'createdAt': Timestamp.now(),
      'image': "userimages/default.jpg",
      'uid': userCredential.user!.uid,
      'status': 'Unavailable',
    });

    print("Account created successfully");
  } catch (e) {
    print(e);
  }
}

Future<void> logIn(String email, String password) async {
  FirebaseAuth _auth = FirebaseAuth.instance;

  try {
    await _auth.signInWithEmailAndPassword(email: email, password: password);

    print("Login Sucessfull");
  } catch (e) {
    print("error $e");
  }
}

Future<void> logOut() async {
  FirebaseAuth _auth = FirebaseAuth.instance;

  try {
    await _auth.signOut();
    print("Logout Sucessfull");
  } catch (e) {
    print("error");
    return null;
  }
}

Future<void> updateName(String newName) async {
  FirebaseAuth _auth = FirebaseAuth.instance;
  User? user = _auth.currentUser;
  FirebaseFirestore _firestore = FirebaseFirestore.instance;

  try {
    if (user != null) {
      await user.updateDisplayName(newName);
      await user.reload();
      user = _auth.currentUser;
      print(
          "Name updated successfully in Firebase Authentication to ${user!.displayName}");

      await _firestore.collection('users').doc(user.uid).update({
        'name': newName,
      });
      print("Name updated successfully in Firestore to ${newName}");
    } else {
      print("No user is signed in");
    }
  } catch (e) {
    print(e);
  }
}

Future<void> updateEmail(String newEmail) async {
  String password = getTextFieldValue();
  FirebaseAuth _auth = FirebaseAuth.instance;
  User? user = _auth.currentUser;
  FirebaseFirestore _firestore = FirebaseFirestore.instance;
  try {
    if (user != null) {
      // Re-authenticate the user
      AuthCredential credential = EmailAuthProvider.credential(
        email: user.email!,
        password: password,
      );
      await user.reauthenticateWithCredential(credential);

      // Update the email
      await user.updateEmail(newEmail);
      await user.reload();
      user = _auth.currentUser;
      print(
          "Email updated successfully in Firebase Authentication to ${user!.email}");

      // Update Firestore
      await _firestore.collection('users').doc(user.uid).update({
        'email': newEmail,
      });
      print("Email updated successfully in Firestore to ${newEmail}");
    } else {
      print("No user is signed in");
    }
  } catch (e) {
    print("Failed to update email: $e");
  }
}

Future<void> updatePassword(
    String email, String currentPassword, String newPassword) async {
  FirebaseAuth _auth = FirebaseAuth.instance;
  User? user = _auth.currentUser;

  try {
    if (user != null) {
      // Re-authenticate the user
      AuthCredential credential = EmailAuthProvider.credential(
        email: email,
        password: currentPassword,
      );

      await user.reauthenticateWithCredential(credential);
      print("User re-authenticated successfully");

      // Update the password
      await user.updatePassword(newPassword);
      print("Password updated successfully");
    } else {
      print("No user is signed in");
    }
  } catch (e) {
    print("Failed to update password: $e");
  }
}

Future<void> changeUserProfileImage(String imageName) async {
  FirebaseAuth _auth = FirebaseAuth.instance;
  FirebaseFirestore _firestore = FirebaseFirestore.instance;
  User? user = _auth.currentUser;

  try {
    if (user != null) {
      await _firestore.collection('users').doc(user.uid).update({
        'image': 'userimages/$imageName',
      });
      print(
          "Profile image name updated successfully in Firestore to $imageName");
    } else {
      print("No user is signed in");
    }
  } catch (e) {
    print("Failed to update profile image: $e");
  }
}
