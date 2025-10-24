// ignore_for_file: prefer_const_literals_to_create_immutables, prefer_const_constructors

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'dart:convert'; // Import JSON codec
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../globalstate.dart';
import 'cart.dart';

class snack extends StatefulWidget {
  final String baseUrl;
  const snack({Key? key, required this.baseUrl}) : super(key: key);
  @override
  _SnackState createState() => _SnackState();
}

class _SnackState extends State<snack> {
  List<dynamic> snacks = []; // List to store snack data
  double totalPrice = 0.0; // Variable to store the total price
  String discountDescription = "";
  String? userId;

  @override
  void initState() {
    super.initState();
    fetchSnacks();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // This method is called immediately after initState the first time the widget is built, and whenever dependencies change.
    userId = Provider.of<GlobalState>(context).id;
  }

  void fetchSnacks() async {
    try {
      // Replace the URL with the actual endpoint where your snacks data is available
      var url = Uri.parse('${widget.baseUrl}/snacks/getsnack');
      var response = await http.get(url);

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);

        setState(() {
          snacks = data
              .map((item) => {
                    "snack_id": item["_id"],
                    "snack_name": item["snack_name"],
                    "photo": item["photo"],
                    "description": item["description"],
                    "sizes": item[
                        "sizes"], // Make sure to include sizes for modal dialog
                  })
              .toList();
        });
      } else {
        throw Exception('Failed to load snacks');
      }
    } catch (e) {
      // Handle errors or no network connection
      print('Error fetching snacks: $e');
    }
  }

  void addToCart(
      BuildContext context, dynamic snack, Map<String, int> quantities) {
    print("User ID: $userId"); // Debugging statement
    double totalPrice = 0.0;
    quantities.forEach((key, value) {
      totalPrice +=
          snack['sizes'].firstWhere((s) => s['size'] == key)['price'] * value;
    });

    print("Total Price: $totalPrice"); // Check total price calculation
    print("Quantities: $quantities"); // Check quantities

    SnackModel newItem = SnackModel(
      snack_id: snack['snack_id'], // Correctly reference snack_id
      name: snack['snack_name'],
      price: totalPrice,
      photo: snack['photo'],
      sizesQuantities: quantities,
      discountDescription: "10% Discount",
    );

    print(
        "New item to add: ${newItem.toJson()}"); // Check the snack model instance before adding to cart

    Provider.of<Cart>(context, listen: false).addItem(userId ?? '', newItem);
    print("Item added to cart");

    Navigator.of(context).pop(); // Close the modal after adding to cart
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text("Snack Menu"),
        centerTitle: true,
        backgroundColor: Colors.white,
      ),
      body: GridView.builder(
        padding: EdgeInsets.all(8),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2, // Adjust the number of items per row
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 0.8, // Adjust the ratio based on your content
        ),
        itemCount: snacks.length,
        itemBuilder: (context, index) {
          return buildSnackCard(context, snacks[index]);
        },
      ),
    );
  }

  Widget buildSnackCard(BuildContext context, dynamic snack) {
    return GestureDetector(
      onTap: () => showSnackDialog(context, snack),
      child: Container(
        margin: EdgeInsets.all(8),
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              spreadRadius: 0,
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
          borderRadius: BorderRadius.circular(12),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                'snackimages/${snack['photo']}',
                fit: BoxFit.cover,
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        Colors.black.withOpacity(0.7),
                        Colors.transparent
                      ],
                    ),
                  ),
                  padding: EdgeInsets.all(10),
                  child: Text(
                    snack['snack_name'],
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void showSnackDialog(BuildContext context, dynamic snack) {
    Map<String, int> quantities = {};
    for (var size in snack['sizes']) {
      quantities[size['size']] = 0;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.lightBlue[50]!,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25.0)),
      ),
      builder: (BuildContext context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  CircleAvatar(
                    radius: 40,
                    backgroundImage:
                        AssetImage('snackimages/${snack['photo']}'),
                  ),
                  SizedBox(height: 20),
                  Text(
                    snack['snack_name'],
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 10),
                  Text(
                    snack['description'],
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                  ),
                  Divider(height: 30, thickness: 2),
                  ...snack['sizes'].map<Widget>((size) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Text(size['size'],
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.w500)),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              IconButton(
                                icon:
                                    Icon(Icons.remove_circle_outline, size: 30),
                                onPressed: () {
                                  setState(() {
                                    int currentValue =
                                        quantities[size['size']] ?? 0;
                                    quantities[size['size']] =
                                        currentValue > 0 ? currentValue - 1 : 0;
                                  });
                                },
                                color: Colors.blue,
                              ),
                              SizedBox(width: 15),
                              Text(
                                '${quantities[size['size']] ?? 0}',
                                style: TextStyle(
                                    fontSize: 20, fontWeight: FontWeight.bold),
                                textAlign: TextAlign.center,
                              ),
                              SizedBox(width: 15),
                              IconButton(
                                icon: Icon(Icons.add_circle_outline, size: 30),
                                onPressed: () {
                                  setState(() {
                                    quantities[size['size']] =
                                        (quantities[size['size']] ?? 0) + 1;
                                  });
                                },
                                color: Colors.blue,
                              ),
                            ],
                          ),
                          Text(
                            '\₪${size['price']}',
                            style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.black),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                  SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: () {
                      addToCart(context, snack, quantities);
                      print('Added to cart with all sizes');
                    },
                    icon:
                        Icon(Icons.shopping_bag_outlined, color: Colors.white),
                    label: Text('Add to Cart'),
                    style: ElevatedButton.styleFrom(
                      foregroundColor: Colors.white,
                      backgroundColor: Colors.blue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18.0),
                      ),
                      padding:
                          EdgeInsets.symmetric(horizontal: 50, vertical: 12),
                      elevation: 5,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.close, color: Colors.redAccent),
                    label: Text('Close',
                        style:
                            TextStyle(color: Colors.redAccent, fontSize: 16)),
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.redAccent,
                      padding:
                          EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}
