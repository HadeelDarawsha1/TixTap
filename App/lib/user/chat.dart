import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

import 'package:chat_bubbles/chat_bubbles.dart';
import 'package:timezone/timezone.dart' as tz;

class ChatScreen extends StatefulWidget {
  final String selectedUserEmail;
  final String selectedUserName;
  final String selectedUserimage;

  ChatScreen({
    required this.selectedUserEmail,
    required this.selectedUserName,
    required this.selectedUserimage,
  });

  @override
  _ChatScreenState createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  late User _currentUser;
  late String conversationId;
  bool isConversationIdInitialized = false;
  late tz.Location _palestineTimeZone;

  @override
  void initState() {
    super.initState();
    _initializeUserAndConversationId();
    _initializeTimeZone();
    _markMessagesAsRead();
  }

  void _initializeTimeZone() {
    _palestineTimeZone = tz.getLocation('Asia/Gaza');
  }

  void _initializeUserAndConversationId() {
    _currentUser = _auth.currentUser!;
    conversationId =
        _getConversationId(_currentUser.email!, widget.selectedUserEmail);
    _markMessagesAsRead(); // Mark messages as read when conversationId is initialized
    setState(() {
      isConversationIdInitialized = true;
    });
  }

  String _getConversationId(String user1, String user2) {
    return user1.hashCode <= user2.hashCode ? '$user1-$user2' : '$user2-$user1';
  }

  void _sendMessage() async {
    DateTime dateTime = DateTime.now();

    String formattedDay =
        DateFormat('yyyy-MM-dd').format(dateTime); // e.g., 2024-06-26

    if (_messageController.text.isNotEmpty) {
      await _firestore
          .collection('conversations')
          .doc(conversationId)
          .collection('messages')
          .add({
        'text': _messageController.text,
        'from': _currentUser.email,
        'to': widget.selectedUserEmail,
        'createdAt': Timestamp.now(),
        'Day': formattedDay,
        'read': false, // Add this field
      });
      _messageController.clear();
    }
  }

  void _markMessagesAsRead() async {
    await _firestore
        .collection('conversations')
        .doc(conversationId)
        .collection('messages')
        .where('to', isEqualTo: _currentUser.email)
        .where('read', isEqualTo: false)
        .get()
        .then((querySnapshot) {
      for (var doc in querySnapshot.docs) {
        doc.reference.update({'read': true});
      }
    });
  }

  String _formatTimestamp(Timestamp timestamp) {
    DateTime dateTime = timestamp.toDate();
    var palestineTime = tz.TZDateTime.from(dateTime, _palestineTimeZone);
    var now = tz.TZDateTime.now(_palestineTimeZone);
    var difference = now.difference(palestineTime);

    if (difference.inDays == 0) {
      return 'Today, ${DateFormat('h:mm a').format(palestineTime)}';
    } else if (difference.inDays == 1) {
      return 'Yesterday, ${DateFormat('h:mm a').format(palestineTime)}';
    } else {
      return '${DateFormat('EEEE, h:mm a').format(palestineTime)}';
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!isConversationIdInitialized) {
      return Scaffold(
        appBar: AppBar(
          title: Text('Chat'),
        ),
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.selectedUserName),
        centerTitle: true,
        leadingWidth: 100,
        leading: Row(
          children: [
            IconButton(
              icon: Icon(Icons.arrow_back),
              onPressed: () {
                Navigator.pop(context);
              },
            ),
            CircleAvatar(
              backgroundImage: AssetImage(widget.selectedUserimage),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _firestore
                  .collection('conversations')
                  .doc(conversationId)
                  .collection('messages')
                  .orderBy('createdAt', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return Center(child: CircularProgressIndicator());
                }
                final messages = snapshot.data!.docs;
                List<Widget> messageWidgets = _buildMessageWidgets(messages);
                return ListView(
                  reverse: true,
                  children: messageWidgets,
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: InputDecoration(
                      hintText: "Send Message",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(50),
                      ),
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.send),
                  onPressed: _sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildMessageWidgets(List<QueryDocumentSnapshot> messages) {
    return messages.map((message) {
      bool isMe = message['from'] == _currentUser.email;
      var messageTime = (message['createdAt'] as Timestamp).toDate();
      var palestineTime = tz.TZDateTime.from(messageTime, _palestineTimeZone);
      String formattedTime = _formatTimestamp(message['createdAt']);

      return Column(
        crossAxisAlignment:
            isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: BubbleSpecialThree(
              isSender: isMe,
              text: message['text'],
              color: isMe ? Color(0xFF1B97F3) : Colors.grey[300]!,
              tail: true,
              textStyle: TextStyle(
                color: isMe ? Colors.white : Colors.black,
                fontSize: 16,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Text(
              formattedTime,
              style: TextStyle(
                color: Colors.grey,
                fontSize: 12,
              ),
            ),
          ),
        ],
      );
    }).toList();
  }
}
