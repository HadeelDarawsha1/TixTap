import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class AcceptHallTab extends StatefulWidget {
  @override
  _AcceptHallTabState createState() => _AcceptHallTabState();
}

class _AcceptHallTabState extends State<AcceptHallTab> {
  late Future<List<HallRequest>> hallRequests;

  @override
  void initState() {
    super.initState();
    hallRequests = fetchHallRequests();
  }

  Future<List<HallRequest>> fetchHallRequests() async {
    final response =
        await http.get(Uri.parse('http://localhost:3000/hall/all-false'));
    if (response.statusCode == 200) {
      List jsonResponse = json.decode(response.body);
      return jsonResponse.map((data) => HallRequest.fromJson(data)).toList();
    } else {
      throw Exception('Failed to load hall requests');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = _buildAppTheme(context);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('Hall Requests', style: theme.textTheme.titleLarge),
        backgroundColor: Colors.white,
        centerTitle: true,
      ),
      body: FutureBuilder<List<HallRequest>>(
        future: hallRequests,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done) {
            if (snapshot.hasError) {
              return Center(
                  child: Text("Error: ${snapshot.error}",
                      style: theme.textTheme.titleLarge));
            }
            return ListView.builder(
              itemCount: snapshot.data?.length ?? 0,
              itemBuilder: (context, index) =>
                  _buildHallRequestCard(context, snapshot.data![index], theme),
            );
          } else {
            return Center(child: CircularProgressIndicator());
          }
        },
      ),
    );
  }

  ThemeData _buildAppTheme(BuildContext context) {
    return Theme.of(context).copyWith(
      colorScheme: Theme.of(context).colorScheme.copyWith(
            primary: Colors.lightBlueAccent,
            secondary: Colors.lightBlue,
            onPrimary: Colors.white,
            onSecondary: Colors.white,
          ),
      textTheme: Theme.of(context).textTheme.apply(
            bodyColor: Colors.blueGrey[800],
            displayColor: Colors.blueGrey[900],
          ),
      cardTheme: CardTheme(
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 4,
        margin: EdgeInsets.all(10),
      ),
      buttonTheme: ButtonThemeData(
        buttonColor: Colors.lightBlue,
        textTheme: ButtonTextTheme.primary,
      ),
    );
  }

  Widget _buildHallRequestCard(
      BuildContext context, HallRequest hallRequest, ThemeData theme) {
    return Card(
      color: Colors.blue[50],
      child: Padding(
        padding: EdgeInsets.all(10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              title: Text('${hallRequest.firstName} ${hallRequest.lastName}',
                  style: theme.textTheme.titleLarge),
              subtitle:
                  Text(hallRequest.email, style: theme.textTheme.titleMedium),
            ),
            Divider(),
            Padding(
              padding: EdgeInsets.symmetric(vertical: 8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Title: ${hallRequest.title}',
                      style: theme.textTheme.bodyLarge),
                  SizedBox(height: 5),
                  Text('Type: ${hallRequest.type}',
                      style: theme.textTheme.bodyMedium),
                  SizedBox(height: 5),
                  Text('Description: ${hallRequest.description}',
                      style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton(
                onPressed: () => showEditDialog(context, hallRequest, theme),
                style: ElevatedButton.styleFrom(
                  foregroundColor: theme.colorScheme.onSecondary,
                  backgroundColor: theme.colorScheme.secondary,
                ),
                child: Text('Approve'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void showEditDialog(
      BuildContext context, HallRequest hallRequest, ThemeData theme) {
    TextEditingController priceController = TextEditingController();
    TextEditingController discountController = TextEditingController();
    final _formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: Text('Approve Booking', style: theme.textTheme.titleLarge),
          content: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Text('Please review the booking details:',
                        style: theme.textTheme.titleMedium),
                  ),
                  Text('Description: ${hallRequest.description}',
                      style: theme.textTheme.bodyLarge),
                  SizedBox(height: 20),
                  TextFormField(
                    controller: priceController,
                    decoration: InputDecoration(
                        labelText: 'Price',
                        border: OutlineInputBorder(),
                        labelStyle: theme.textTheme.titleMedium),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter a price';
                      }
                      double? price = double.tryParse(value);
                      if (price == null) {
                        return 'Please enter a valid number';
                      }
                      if (price <= 0) {
                        return 'Please enter a price greater than zero';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 20),
                  TextFormField(
                    controller: discountController,
                    decoration: InputDecoration(
                        labelText: 'Response Description',
                        border: OutlineInputBorder(),
                        labelStyle: theme.textTheme.titleMedium),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                if (_formKey.currentState!.validate()) {
                  Navigator.of(context).pop();
                  updateHallRequest(
                      hallRequest.id,
                      double.parse(priceController.text),
                      discountController.text);
                }
              },
              child: Text('Confirm',
                  style:
                      theme.textTheme.labelLarge?.copyWith(color: Colors.blue)),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Cancel',
                  style: theme.textTheme.labelLarge
                      ?.copyWith(color: Colors.black)),
            ),
          ],
        );
      },
    );
  }

  Future<void> updateHallRequest(
      String hallId, double price, String discountDescription) async {
    final response = await http.put(
      Uri.parse('http://localhost:3000/hall/$hallId'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode({
        'price': price,
        'discountDescription': discountDescription,
      }),
    );

    if (response.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Booking updated successfully')),
      );
      setState(() {
        hallRequests = fetchHallRequests();
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update booking')),
      );
    }
  }
}

class HallRequest {
  final String id;
  final String title;
  final String type;
  final String description;
  final String email;
  final String firstName;
  final String lastName;

  HallRequest({
    required this.id,
    required this.title,
    required this.type,
    required this.description,
    required this.email,
    required this.firstName,
    required this.lastName,
  });

  factory HallRequest.fromJson(Map<String, dynamic> json) {
    return HallRequest(
      id: json['_id'] ?? '',
      title: json['title'] ?? 'No title provided',
      type: json['type'] ?? 'No type specified',
      description: json['description'] ?? 'No description provided',
      email: json['user']['email'] ?? 'No email provided',
      firstName: json['user']['firstName'] ?? 'No first name',
      lastName: json['user']['lastName'] ?? 'No last name',
    );
  }
}
