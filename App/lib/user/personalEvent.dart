// ignore_for_file: unnecessary_null_comparison

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:provider/provider.dart';
import 'package:flutter_application_1/globalstate.dart';

class PersonalScreen extends StatefulWidget {
  final String baseUrl;
  const PersonalScreen({Key? key, required this.baseUrl}) : super(key: key);

  @override
  _PersonalScreenState createState() => _PersonalScreenState();
}

class _PersonalScreenState extends State<PersonalScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  String? _type;
  String _title = '';
  String _description = '';

  @override
  Widget build(BuildContext context) {
    ThemeData localTheme = ThemeData(
      primarySwatch: Colors.blue,
      colorScheme: ColorScheme.light(
        primary: Colors.blue,
        secondary: Colors.blueAccent,
        onSecondary: Colors.white,
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Colors.blue.shade100),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Colors.blue.shade300),
        ),
      ),
    );

    return Theme(
      data: localTheme,
      child: Scaffold(
        appBar: AppBar(
          title: Text('Book Your Hall'),
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          padding: EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                buildImageSection(),
                SizedBox(height: 20),
                buildTitleField(),
                SizedBox(height: 20),
                buildTypeDropdown(),
                SizedBox(height: 20),
                buildDescriptionField(),
                SizedBox(height: 20),
                buildSubmitButton(),
                SizedBox(height: 20),
                buildCheckResponseButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildImageSection() {
    return Container(
      height: 250,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        image: DecorationImage(
          image: AssetImage('images/special.jpeg'),
          fit: BoxFit.cover,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
    );
  }

  Widget buildTitleField() {
    return TextFormField(
      decoration: InputDecoration(
        labelText: 'Title',
        hintText: 'Enter a brief title for your event',
        prefixIcon: Icon(Icons.title),
      ),
      validator: (value) =>
          value == null || value.isEmpty ? 'Please enter a title' : null,
      onSaved: (value) => _title = value ?? '',
    );
  }

  Widget buildTypeDropdown() {
    return DropdownButtonFormField<String>(
      decoration: InputDecoration(
        labelText: 'Type of Event',
        prefixIcon: Icon(Icons.event),
      ),
      value: _type,
      items: <String>['specific movie', 'personal event']
          .map<DropdownMenuItem<String>>((String value) {
        return DropdownMenuItem<String>(
          value: value,
          child: Text(value),
        );
      }).toList(),
      onChanged: (value) {
        setState(() {
          _type = value;
        });
      },
      onSaved: (value) => _type = value!,
      validator: (value) =>
          value == null ? 'Please select the type of event' : null,
    );
  }

  Widget buildDescriptionField() {
    return TextFormField(
      decoration: InputDecoration(
        labelText: 'Description',
        hintText: 'Provide all details including time, date, snacks, etc.',
        prefixIcon: Icon(Icons.description),
      ),
      validator: (value) => value == null || value.isEmpty
          ? 'Please enter a detailed description'
          : null,
      onSaved: (value) => _description = value ?? '',
      keyboardType: TextInputType.multiline,
      maxLines: 5,
    );
  }

  Widget buildSubmitButton() {
    return ElevatedButton(
      onPressed: _submitForm,
      child: Text('Submit Request'),
      style: ElevatedButton.styleFrom(
        foregroundColor: Colors.white,
        backgroundColor: Colors.blue,
        padding: EdgeInsets.symmetric(vertical: 12.0),
        textStyle: TextStyle(fontSize: 18),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  Widget buildCheckResponseButton() {
    return ElevatedButton(
      onPressed: checkAdminResponse,
      child: Text('Check Response'),
      style: ElevatedButton.styleFrom(
        foregroundColor: Colors.blue,
        backgroundColor: Color.fromARGB(255, 219, 217, 217),
        padding: EdgeInsets.symmetric(vertical: 12.0),
        textStyle: TextStyle(fontSize: 18),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    try {
      final response = await http.post(
        Uri.parse('${widget.baseUrl}/hall'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(<String, dynamic>{
          'user_id': Provider.of<GlobalState>(context, listen: false).id,
          'type': _type,
          'title': _title,
          'description': _description,
        }),
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Booking request submitted successfully!')),
        );
      } else {
        throw Exception('Failed to submit booking request');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  Future<void> confirmHallBooking() async {
    final userId = Provider.of<GlobalState>(context, listen: false).id;

    try {
      final response = await http.post(
        Uri.parse('${widget.baseUrl}/hall/$userId/$_type'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(<String, dynamic>{
          'user_id': userId,
          'type': _type,
          'title': _title,
          'description': _description,
        }),
      );

      if (response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Booking confirmed successfully!')),
        );
      } else {
        final responseData = jsonDecode(response.body);
        throw Exception(
            'Failed to confirm booking: ${responseData['message']}');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString()}')),
      );
    }
  }

  Future<void> checkAdminResponse() async {
    final userId = Provider.of<GlobalState>(context, listen: false).id;

    if (_type == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please select a type first.')),
      );
      return;
    }

    try {
      final response = await http.get(
        Uri.parse('${widget.baseUrl}/hall/$userId/$_type'),
        headers: <String, String>{
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> halls = jsonDecode(response.body);
        if (halls.isEmpty) {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: Text('No Halls Found'),
              content: Text('No halls found matching your criteria.'),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text('OK'),
                ),
              ],
            ),
          );
        } else {
          showDialog(
            context: context,
            builder: (context) {
              return AlertDialog(
                backgroundColor: Colors.white,
                title: Text('Halls Found'),
                content: SingleChildScrollView(
                  child: ListBody(
                    children: halls.map<Widget>((hall) {
                      final pricingDetails = hall['pricingDetails'].isNotEmpty
                          ? hall['pricingDetails'][0]
                          : null;
                      return ExpansionTile(
                        leading:
                            Icon(Icons.movie, size: 40, color: Colors.blue),
                        title: Text(hall['title'],
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        children: <Widget>[
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ListTile(
                                    leading: Icon(Icons.description,
                                        color: Colors.blue),
                                    title: Text('Description',
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold)),
                                    subtitle: Text(hall['description']),
                                  ),
                                  ListTile(
                                    leading: Icon(Icons.category,
                                        color: Colors.blue),
                                    title: Text('Type',
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold)),
                                    subtitle: Text(hall['type']),
                                  ),
                                  ListTile(
                                    leading:
                                        Icon(Icons.money, color: Colors.blue),
                                    title: Text('Price',
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold)),
                                    subtitle: Text(
                                        '\$${pricingDetails != null ? pricingDetails['price'].toString() : 'N/A'}'),
                                  ),
                                  ListTile(
                                    leading: Icon(Icons.local_offer,
                                        color: Colors.blue),
                                    title: Text('Response Description',
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold)),
                                    subtitle: Text(
                                        '${pricingDetails != null ? pricingDetails['discountDescription'] : 'None'}'),
                                  ),
                                ]),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
                actions: <Widget>[
                  TextButton(
                    onPressed: () => confirmHallBooking(),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check_circle, color: Colors.blue),
                        SizedBox(width: 8),
                        Text('Confirm Details',
                            style: TextStyle(color: Colors.black)),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.cancel, color: Colors.blue),
                        SizedBox(width: 8),
                        Text('Cancel', style: TextStyle(color: Colors.black)),
                      ],
                    ),
                  ),
                ],
              );
            },
          );
        }
      } else {
        throw Exception(
            'Failed to load halls. Status code: ${response.statusCode}');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('you dont have a request..')),
      );
    }
  }
}
