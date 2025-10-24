import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart' as tz;
import 'chat.dart';

class UserSelectionScreen extends StatefulWidget {
  @override
  _UserSelectionScreenState createState() => _UserSelectionScreenState();
}

class _UserSelectionScreenState extends State<UserSelectionScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  User? _currentUser;
  late tz.Location _palestineTimeZone;

  @override
  void initState() {
    super.initState();
    _initializeTimeZone();
    _initializeCurrentUser();
  }

  void _initializeTimeZone() {
    _palestineTimeZone = tz.getLocation('Asia/Gaza');
  }

  void _initializeCurrentUser() {
    _auth.authStateChanges().listen((User? user) {
      if (mounted) {
        setState(() {
          _currentUser = user;
        });
      }
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  String _getConversationId(String user1, String user2) {
    return user1.hashCode <= user2.hashCode ? '$user1-$user2' : '$user2-$user1';
  }

  String _formatTimestamp(Timestamp timestamp) {
    DateTime dateTime = timestamp.toDate();
    var palestineTime = tz.TZDateTime.from(dateTime, _palestineTimeZone);
    var now = tz.TZDateTime.now(_palestineTimeZone);
    var difference = now.difference(palestineTime);

    return '${DateFormat('EEEE').format(palestineTime)}, ${DateFormat('hh:mm a').format(palestineTime)}';
  }

  @override
  Widget build(BuildContext context) {
    if (_currentUser == null) {
      return Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Messages'),
        centerTitle: true,
        leading: Container(),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore.collection('users').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return Center(child: CircularProgressIndicator());
          }
          final users = snapshot.data!.docs.where((user) {
            return user['email'] != _currentUser!.email;
          }).toList();

          return FutureBuilder<List<Map<String, dynamic>>>(
            future: _fetchUsersWithLastMessage(users),
            builder: (context, asyncSnapshot) {
              if (!asyncSnapshot.hasData) {
                return Center(child: CircularProgressIndicator());
              }

              List<Map<String, dynamic>> sortedUsers = asyncSnapshot.data!;
              return ListView(
                children: sortedUsers.map((userMap) {
                  var user = userMap['user'];
                  var lastMessage = userMap['lastMessage'] ?? 'No messages yet';
                  var lastMessageTime = userMap['lastMessageTime'] ?? '';
                  var showBlueCircle = userMap['showBlueCircle'] ?? false;

                  return Column(
                    children: [
                      ListTile(
                        title: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(user['name']),
                            if (lastMessageTime.isNotEmpty)
                              Text(lastMessageTime,
                                  style: TextStyle(
                                      fontSize: 12, color: Colors.grey)),
                          ],
                        ),
                        subtitle: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(child: Text(lastMessage)),
                            if (showBlueCircle)
                              Container(
                                child: Icon(Icons.circle,
                                    color: Colors.blue, size: 10),
                              ),
                          ],
                        ),
                        leading: CircleAvatar(
                          backgroundImage: AssetImage(user['image']),
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ChatScreen(
                                selectedUserEmail: user['email'],
                                selectedUserName: user['name'],
                                selectedUserimage: user['image'],
                              ),
                            ),
                          );
                        },
                      ),
                      Divider(thickness: 0.2),
                    ],
                  );
                }).toList(),
              );
            },
          );
        },
      ),
    );
  }

  Future<List<Map<String, dynamic>>> _fetchUsersWithLastMessage(
      List<QueryDocumentSnapshot> users) async {
    List<Map<String, dynamic>> usersWithLastMessage = [];

    for (var userDoc in users) {
      String conversationId =
          _getConversationId(_currentUser!.email!, userDoc['email']);
      QuerySnapshot messageSnapshot = await _firestore
          .collection('conversations')
          .doc(conversationId)
          .collection('messages')
          .orderBy('createdAt', descending: true)
          .limit(1)
          .get();

      var lastMessageDoc =
          messageSnapshot.docs.isNotEmpty ? messageSnapshot.docs.first : null;
      var lastMessage = lastMessageDoc != null ? lastMessageDoc['text'] : null;
      var isUnread = lastMessageDoc != null && lastMessageDoc['read'] == false;
      var lastMessageTime = lastMessageDoc != null
          ? _formatTimestamp(lastMessageDoc['createdAt'] as Timestamp)
          : null;
      var showBlueCircle = isUnread &&
          lastMessageDoc != null &&
          lastMessageDoc['from'] != _currentUser!.email;

      usersWithLastMessage.add({
        'user': userDoc.data(),
        'lastMessage': lastMessage,
        'lastMessageTime': lastMessageTime,
        'showBlueCircle': showBlueCircle,
        'timestamp':
            lastMessageDoc != null ? lastMessageDoc['createdAt'] : null,
      });
    }

    // Sort by timestamp descending
    usersWithLastMessage.sort((a, b) {
      var timestampA = a['timestamp'] ?? Timestamp(0, 0);
      var timestampB = b['timestamp'] ?? Timestamp(0, 0);
      return timestampB.compareTo(timestampA);
    });

    return usersWithLastMessage;
  }
}
