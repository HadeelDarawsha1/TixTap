import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class UserOrder {
  final String userName;
  final String userEmail;
  final List<Order> orders;

  UserOrder({
    required this.userName,
    required this.userEmail,
    required this.orders,
  });

  factory UserOrder.fromJson(Map<String, dynamic> json) {
    List<Order> orders = (json['orders'] as List)
        .map((order) => Order.fromJson(order as Map<String, dynamic>))
        .toList();
    return UserOrder(
      userName: json['userName'],
      userEmail: json['userEmail'],
      orders: orders,
    );
  }
}

class Order {
  final String snackName;
  final String snackPhoto;
  final String snackBranch;
  final double totalPrice;
  final List<SizeQuantity> sizes;
  final String discountDescription;

  Order({
    required this.snackName,
    required this.snackPhoto,
    required this.snackBranch,
    required this.totalPrice,
    required this.sizes,
    required this.discountDescription,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    List<SizeQuantity> sizes = (json['sizes'] as List)
        .map((size) => SizeQuantity.fromJson(size as Map<String, dynamic>))
        .toList();
    return Order(
      snackName: json['snackName'],
      snackPhoto: 'snackimages/' + (json['snackPhoto'] ?? 'logosnack.jpg'),
      snackBranch: json['snackBranch'],
      totalPrice: json['totalPrice'].toDouble(),
      sizes: sizes,
      discountDescription: json['discountDescription'],
    );
  }
}

class SizeQuantity {
  final String size;
  final int quantity;

  SizeQuantity({
    required this.size,
    required this.quantity,
  });

  factory SizeQuantity.fromJson(Map<String, dynamic> json) {
    return SizeQuantity(
      size: json['size'],
      quantity: json['quantity'],
    );
  }
}

class SnacksTab extends StatefulWidget {
  @override
  _SnacksTabState createState() => _SnacksTabState();
}

class _SnacksTabState extends State<SnacksTab> {
  Future<List<UserOrder>> _fetchOrders() async {
    try {
      final response =
          await http.get(Uri.parse('http://localhost:3000/Sticket/get'));
      if (response.statusCode == 200) {
        List jsonResponse = json.decode(response.body);
        return jsonResponse
            .map((userOrder) => UserOrder.fromJson(userOrder))
            .toList();
      } else {
        throw Exception('Failed to load orders');
      }
    } catch (e) {
      throw Exception('Failed to load orders from API: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('User Snacks Orders'),
        // backgroundColor: Colors.blue[800],
        backgroundColor: Colors.white,
      ),
      body: FutureBuilder<List<UserOrder>>(
        future: _fetchOrders(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          } else if (snapshot.hasData) {
            return ListView.builder(
              itemCount: snapshot.data?.length,
              itemBuilder: (context, index) {
                UserOrder userOrder = snapshot.data![index];
                double totalOrderPrice = userOrder.orders
                    .fold(0, (sum, item) => 0 + item.totalPrice);
                String uniqueDiscountDescription = userOrder.orders
                    .map((e) => e.discountDescription)
                    .toSet()
                    .join('\n');

                return Card(
                  color: Colors.blue[50],
                  elevation: 4,
                  margin: EdgeInsets.all(8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(userOrder.userName,
                            style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.blue[700])),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Text(userOrder.userEmail,
                            style: TextStyle(
                                fontSize: 16, color: Colors.grey[600])),
                      ),
                      Divider(),
                      ...userOrder.orders
                          .map((order) => ListTile(
                                leading: CircleAvatar(
                                  backgroundImage: AssetImage(order.snackPhoto),
                                  radius: 25,
                                ),
                                title: Text(order.snackName),
                                subtitle: Text(
                                    'Sizes: ${order.sizes.map((size) => "${size.size}: ${size.quantity}").join(", ")}'),
                              ))
                          .toList(),
                      Divider(),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                                'Total Order Price: ₪${totalOrderPrice.toStringAsFixed(2)}',
                                style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.blue[900])),
                            Text(uniqueDiscountDescription,
                                style: TextStyle(color: Colors.red[600])),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          } else {
            return Center(
                child: Text("No orders found",
                    style: TextStyle(color: Colors.blue[800])));
          }
        },
      ),
    );
  }
}
