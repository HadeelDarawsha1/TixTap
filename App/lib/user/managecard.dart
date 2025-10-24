import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import '../globalstate.dart';

class CardPage extends StatefulWidget {
  final String baseUrl;
  final String userId;
  const CardPage({Key? key, required this.baseUrl, required this.userId})
      : super(key: key);

  @override
  _CardPageState createState() => _CardPageState();
}

class _CardPageState extends State<CardPage> {
  String cardNumber = '****************';
  String nameOnCard = 'Name';
  String expiryDate = '00/00';
  String securityCode = '***';
  double balance = 0.0;
  bool hasCard = false;

  @override
  void initState() {
    super.initState();
    fetchCardInfo();
  }

  Future<void> fetchCardInfo() async {
    try {
      final response =
          await http.get(Uri.parse('${widget.baseUrl}/card/${widget.userId}'));
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        setState(() {
          cardNumber = data['card_number'] ?? 'Unavailable';
          nameOnCard =
              '${Provider.of<GlobalState>(context, listen: false).firstName} ${Provider.of<GlobalState>(context, listen: false).lastName}' ??
                  'Unavailable';
          expiryDate = data['expiry_date'] ?? '00/00';
          securityCode = data['Account password'] ?? '***';
          balance = (data['balance'] ?? 0).toDouble();
          hasCard = data['card_number'] != null;
        });
      } else {
        setState(() {
          hasCard = false;
        });
      }
    } catch (e) {
      print('Failed to load card: $e');
    }
  }

  Future<void> createCard() async {
    try {
      // Send POST request to create the card
      final response = await http.post(
        Uri.parse('${widget.baseUrl}/card/${widget.userId}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({/* Include any required fields here */}),
      );
      if (response.statusCode == 200) {
        // If the card is created successfully, fetch the new card info
        createCreditex();
        fetchCardInfo();

        // Optionally, show a success dialog
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Text('Success'),
            content: Text('Card created successfully!'),
            actions: <Widget>[
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text('OK'),
              ),
            ],
          ),
        );
      } else {
        throw Exception('Failed to create card');
      }
    } catch (e) {
      // Show an error if the creation failed
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('Error'),
          content: Text('Failed to create card: ${e.toString()}'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('OK'),
            ),
          ],
        ),
      );
    }
  }

  Future<void> createCreditex() async {
    try {
      final response = await http.post(
        Uri.parse('${widget.baseUrl}/creditex/${widget.userId}'),
        headers: {'Content-Type': 'application/json'},
        //body: jsonEncode(creditexData),
      );

      if (response.statusCode == 200) {
        // Handle successful response
        final data = jsonDecode(response.body);
        /*
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text('Success'),
            content: Text('Creditex created successfully!'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: Text('OK'),
              ),
            ],
          ),
        );
        */
      } else if (response.statusCode == 404) {
        // User not found
        showErrorDialog('User not found.');
      } else if (response.statusCode == 400) {
        // Validation error
        final errorData = jsonDecode(response.body);
        showErrorDialog(errorData['message']);
      } else {
        // Other errors
        showErrorDialog('Failed to create creditex');
      }
    } catch (e) {
      // Handle any errors that occur during the network request
      showErrorDialog('Error: $e');
    }
  }

  void showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> rechargeCard() async {
    final TextEditingController amountController = TextEditingController();
    final TextEditingController passwordController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Recharge Card'),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                TextField(
                  controller: amountController,
                  decoration: InputDecoration(labelText: 'Amount to Transfer'),
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                ),
                TextField(
                  controller: passwordController,
                  decoration: InputDecoration(labelText: 'Acount password'),
                  obscureText: true,
                ),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () async {
                Navigator.of(context)
                    .pop(); // Close the dialog to get user input
                final double? amount = double.tryParse(amountController.text);
                if (amount == null || amount <= 0) {
                  showSnackbar(
                      'Please enter a valid amount greater than zero.');
                  return;
                }
                final password = passwordController.text;
                if (password.isEmpty) {
                  showSnackbar('Password is required.');
                  return;
                }
                try {
                  final response = await http.post(
                    Uri.parse(
                        '${widget.baseUrl}/card/transfer/${widget.userId}'),
                    headers: {'Content-Type': 'application/json'},
                    body: jsonEncode({
                      'transfer_amount': amount,
                      //'password': password,
                    }),
                  );
                  if (response.statusCode == 200) {
                    final responseData = jsonDecode(response.body);
                    print("Response data: ${responseData}"); // Debug log
                    setState(() {
                      balance = responseData['card'][
                          'balance']; // Update balance if response is successful
                    });
                    // showSnackbar('Transaction processed. New balance: \$${balance.toStringAsFixed(2)}');
                  } else {
                    // showSnackbar('Error processing transaction.');
                  }
                } catch (e) {
                  // showSnackbar('Failed to transfer amount: $e');
                }
                showSnackbar('Transaction processed Done');
              },
              child: Text('Submit'),
            ),
          ],
        );
      },
    );
  }

  void showSnackbar(String message) {
    final snackBar =
        SnackBar(content: Text(message), duration: Duration(seconds: 2));
    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Payment Details'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              if (hasCard) ...[
                CardWidget(
                  cardNumber: cardNumber,
                  nameOnCard: nameOnCard,
                  expiryDate: expiryDate,
                  securityCode: securityCode,
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () async {
                    await fetchCardInfo(); // Fetch latest card info before showing balance
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        content: Text(
                            "Current Balance: \₪${balance.toStringAsFixed(2)}"),
                        actions: <Widget>[
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: Text('OK'),
                          ),
                        ],
                      ),
                    );
                  },
                  child: const Text('Show Balance'),
                  style: ButtonStyle(
                    backgroundColor:
                        MaterialStateProperty.all<Color>(Colors.blue),
                    foregroundColor:
                        MaterialStateProperty.all<Color>(Colors.white),
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: rechargeCard,
                  child: const Text('Recharge Card'),
                  style: ElevatedButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: Colors.blue,
                    padding: EdgeInsets.symmetric(horizontal: 50, vertical: 20),
                    textStyle: TextStyle(fontSize: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                ),
              ] else ...[
                Column(
                  mainAxisAlignment: MainAxisAlignment
                      .start, // Align items to the start of the column
                  crossAxisAlignment:
                      CrossAxisAlignment.center, // Center items horizontally
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(
                          top: 16.0, left: 16.0, right: 16.0),
                      child: Text(
                        "Here you can view your card, but you currently do not have one. "
                        "Order it now directly. We will provide you with a card exclusive to our site, "
                        "which you can then use for your payments.",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[800],
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    SizedBox(height: 20),
                    CardWidget(
                      cardNumber: '**************',
                      nameOnCard: 'TixTap',
                      expiryDate: '00/00',
                      securityCode: '*',
                    ),
                    SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: createCard,
                      child: const Text('Create Card'),
                      style: ElevatedButton.styleFrom(
                        foregroundColor: Colors.white,
                        backgroundColor: Colors.blue,
                        padding:
                            EdgeInsets.symmetric(horizontal: 50, vertical: 20),
                        textStyle: TextStyle(fontSize: 18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class CardWidget extends StatelessWidget {
  final String cardNumber;
  final String nameOnCard;
  final String expiryDate;
  final String securityCode;

  const CardWidget({
    Key? key,
    required this.cardNumber,
    required this.nameOnCard,
    required this.expiryDate,
    required this.securityCode,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 250,
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'images/card.jpeg',
              fit: BoxFit.cover,
            ),
          ),
          Positioned(
            top: 30,
            left: 30,
            child: Text(
              'Tixtap',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Positioned(
            top: 160,
            left: 20,
            child: Text(
              cardNumber,
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Positioned(
            top: 190,
            left: 20,
            child: Text(
              nameOnCard,
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
              ),
            ),
          ),
          Positioned(
            top: 180,
            right: 50,
            child: Text(
              expiryDate,
              style: TextStyle(color: Colors.white, fontSize: 18),
            ),
          ),
        ],
      ),
    );
  }
}
