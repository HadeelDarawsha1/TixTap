import 'package:http/http.dart' as http;
import 'dart:convert';

Future<void> postAdminAction(String adminId, String action) async {
  final url = Uri.parse('http://localhost:3000/action');
  final response = await http.post(
    url,
    headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
    },
    body: jsonEncode(<String, dynamic>{
      'adminId': adminId,
      'action': action,
    }),
  );

  if (response.statusCode == 201) {
    print('Admin action posted successfully');
  } else {
    throw Exception('Failed to post admin action');
  }
}
