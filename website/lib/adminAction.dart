import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'globalstate.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

class AdminActionTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: FutureBuilder<List<AdminAction>>(
        future: getAdminActions(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text('No actions found.'));
          } else {
            final actions = snapshot.data!;
            actions.sort((a, b) => DateTime.parse(b.timestamp).compareTo(
                DateTime.parse(
                    a.timestamp))); // Sort by timestamp in descending order

            return ListView.builder(
              itemCount: actions.length,
              itemBuilder: (context, index) {
                final action = actions[index];
                return Card(
                  color: Colors.blue[50],
                  margin: EdgeInsets.all(8.0),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundImage: action.profilePicture.isNotEmpty
                          ? AssetImage('userimages/${action.profilePicture}')
                          : null,
                      child: action.profilePicture.isEmpty
                          ? Text(action.firstName[0])
                          : null, // Placeholder for profile picture
                    ),
                    title: Text('${action.firstName} ${action.lastName}'),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(action.action),
                        Text(formatTimestamp(action.timestamp)),
                      ],
                    ),
                  ),
                );
              },
            );
          }
        },
      ),
    );
  }

  // Function to get admin actions
  Future<List<AdminAction>> getAdminActions() async {
    final url = Uri.parse('http://localhost:3000/action');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((item) => AdminAction.fromJson(item)).toList();
    } else {
      throw Exception('Failed to load admin actions');
    }
  }

  // Function to format timestamp
  String formatTimestamp(String timestamp) {
    final now = DateTime.now();
    final dateTime = DateTime.parse(timestamp).toLocal();
    final difference = now.difference(dateTime);

    String timeAgo;
    if (difference.inSeconds < 60) {
      timeAgo = '${difference.inSeconds} seconds ago';
    } else if (difference.inMinutes < 60) {
      timeAgo = '${difference.inMinutes} minutes ago';
    } else if (difference.inHours < 24) {
      timeAgo = '${difference.inHours} hours ago';
    } else {
      timeAgo = DateFormat('yyyy-MM-dd – kk:mm').format(dateTime);
    }

    final formattedDate = DateFormat('yyyy-MM-dd – kk:mm').format(dateTime);
    return '$timeAgo, $formattedDate';
  }
}

// Model to represent AdminAction
class AdminAction {
  final String adminId;
  final String action;
  final String timestamp;
  final String firstName;
  final String lastName;
  final String profilePicture;

  AdminAction({
    required this.adminId,
    required this.action,
    required this.timestamp,
    required this.firstName,
    required this.lastName,
    required this.profilePicture,
  });

  factory AdminAction.fromJson(Map<String, dynamic> json) {
    final admin = json['adminId'] ?? {};
    return AdminAction(
      adminId: admin['_id'] ?? '',
      action: json['action'] ?? '',
      timestamp: json['timestamp'] ?? '',
      firstName: admin['firstName'] ??
          'Unknown', // Assign default value if field is null
      lastName:
          admin['lastName'] ?? 'User', // Assign default value if field is null
      profilePicture: admin['profilepicture'] ?? '', // Ensure field is not null
    );
  }
}
