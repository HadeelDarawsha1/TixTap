import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../globalstate.dart';

// SnackModel with encoding and decoding functionality for storage
class SnackModel {
  final String snack_id;
  final String name;
  final double price;
  final String photo;
  final Map<String, int> sizesQuantities;
  final String discountDescription;

  SnackModel({
    required this.snack_id,
    required this.name,
    required this.price,
    required this.photo,
    required this.sizesQuantities,
    required this.discountDescription,
  });

  Map<String, dynamic> toJson() => {
        'snack_id': snack_id,
        'name': name,
        'price': price,
        'photo': photo,
        'sizesQuantities': sizesQuantities,
        'discountDescription': discountDescription,
      };

  static SnackModel fromJson(Map<String, dynamic> json) => SnackModel(
        snack_id: json['snack_id'],
        name: json['name'],
        price: json['price'],
        photo: json['photo'],
        sizesQuantities: Map<String, int>.from(json['sizesQuantities']),
        discountDescription: json['discountDescription'],
      );

  static String encode(List<SnackModel> snacks) => json.encode(
        snacks.map<Map<String, dynamic>>((snack) => snack.toJson()).toList(),
      );

  static List<SnackModel> decode(String snacks) =>
      (json.decode(snacks) as List<dynamic>)
          .map<SnackModel>((item) => SnackModel.fromJson(item))
          .toList();
}

// Cart class to handle user-specific carts
class Cart with ChangeNotifier {
  Map<String, List<SnackModel>> _userCarts = {};

  List<SnackModel> getItems(String userId) => _userCarts[userId] ?? [];

  void addItem(String userId, SnackModel item) {
    if (!_userCarts.containsKey(userId)) {
      _userCarts[userId] = [];
    }
    _userCarts[userId]!.add(item);
    print(
        "Items in cart for $userId: ${_userCarts[userId]?.length}"); // Check the number of items
    notifyListeners();
  }

  void removeItem(String userId, SnackModel item) {
    _userCarts[userId]?.remove(item);
    if (_userCarts[userId]?.isEmpty ?? true) {
      _userCarts.remove(userId);
    }
    notifyListeners();
  }

  void clearCart(String userId) {
    _userCarts.remove(userId);
    notifyListeners();
  }

  Future<void> saveCart(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final cartData = SnackModel.encode(_userCarts[userId] ?? []);
    print("Saving cart data for user $userId: $cartData");
    await prefs.setString('cart_$userId', cartData);
  }

  Future<void> loadCart(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final cartData = prefs.getString('cart_$userId');
    print("Loaded cart data for user $userId: $cartData");
    if (cartData != null && cartData.isNotEmpty) {
      _userCarts[userId] = SnackModel.decode(cartData);
      print("Cart items after load: ${_userCarts[userId]?.length}");
    } else {
      print("No cart data found for user $userId.");
    }
    notifyListeners();
  }
}

// Widget to display individual cart items
class CartItem extends StatelessWidget {
  final SnackModel item;
  final VoidCallback onRemove;

  CartItem({required this.item, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.all(10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Container(
        padding: const EdgeInsets.all(10.0),
        child: Row(
          children: [
            // Image section
            ClipRRect(
              borderRadius: BorderRadius.circular(8.0),
              child: Image.asset(
                'snackimages/${item.photo}',
                width: 100,
                height: 100,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Icon(Icons.error),
              ),
            ),
            SizedBox(width: 10),
            // Details section
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.name,
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  ...item.sizesQuantities.entries
                      .where((entry) => entry.value > 0)
                      .map((entry) => Text('Size ${entry.key}: ${entry.value}',
                          style: TextStyle(fontSize: 16))),
                  Text('Price: \₪ ${item.price}',
                      style: TextStyle(fontSize: 16)),
                  Text('Discount: ${item.discountDescription}',
                      style: TextStyle(fontSize: 16, color: Colors.red)),
                  SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: onRemove,
                    style: ElevatedButton.styleFrom(
                        backgroundColor:
                            const Color.fromARGB(255, 200, 199, 199),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20))),
                    child:
                        Text('Remove', style: TextStyle(color: Colors.black)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// CartPage to display user-specific cart
class CartPage extends StatefulWidget {
  final String baseUrl;
  final String userId;

  CartPage({Key? key, required this.baseUrl, required this.userId})
      : super(key: key);

  @override
  _CartPageState createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  List<Map<String, dynamic>> availableMovies = [];
  String? selectedTicketId;
  String? selectedSnackTicketId;
  List<String> ticketIds = []; // Declare ticketIds as a list of strings

  @override
  void initState() {
    super.initState();
    print("InitState called"); // This should show in the console
    fetchAvailableMovies();
  }

  Future<void> fetchAvailableMovies() async {
    try {
      final url =
          Uri.parse('${widget.baseUrl}/ticket/getU?user_id=${widget.userId}');
      final response =
          await http.get(url, headers: {'Content-Type': 'application/json'});

      if (response.statusCode == 200) {
        final List<dynamic> movieList = json.decode(response.body);
        setState(() {
          availableMovies =
              movieList.map((movie) => movie as Map<String, dynamic>).toList();
          // Populate ticketIds based on availableMovies
          ticketIds = availableMovies
              .expand((movie) => movie['tickets'] ?? [])
              .map<String>((ticket) => ticket['ticket_id'])
              .toList();
        });
        if (movieList.isEmpty) {
          print('No movies available from the server.');
        }
      } else {
        print(
            'Failed to load movies: Server responded with status code ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching movies: $e');
    }
  }

  Future<void> deleteSnackTicket(String snackTicketId) async {
    var url = Uri.parse('${widget.baseUrl}/Sticket/$snackTicketId');
    var response =
        await http.delete(url, headers: {'Content-Type': 'application/json'});

    if (response.statusCode == 200) {
      print('Snack ticket deleted successfully');
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Snack ticket deleted successfully.'),
      ));
      // Reload or update the state to reflect the deleted item
      fetchAvailableMovies(); // Assuming this reloads the data
    } else {
      print('Failed to delete snack ticket: ${response.body}');
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Failed to delete snack ticket.'),
      ));
    }
  }

  Future<void> showMovieSelectionDialog(BuildContext context) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false, // User must tap a button
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: Text('Select Movie',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          content: availableMovies.isEmpty
              ? Text('No movies available')
              : SingleChildScrollView(
                  child: ListBody(
                    children: availableMovies.map((movie) {
                      return ListTile(
                        leading: movie['showPhoto'] != null
                            ? Image.network(movie['showPhoto'],
                                width: 50, height: 50, fit: BoxFit.cover)
                            : null,
                        title: Text(movie['showName'] ?? 'Unknown'),
                        onTap: () {
                          if (movie['tickets'] != null &&
                              movie['tickets'].isNotEmpty) {
                            selectedTicketId = movie['tickets'][0][
                                'ticket_id']; // Ensure ticket_id is retrieved correctly
                            print(
                                'Selected Ticket ID: $selectedTicketId'); // Add print statement to confirm ticket_id
                          } else {
                            print('No tickets available for this movie.');
                          }
                          Navigator.of(context).pop();
                          showConfirmMovieSelectionDialog(context, movie);
                        },
                      );
                    }).toList(),
                  ),
                ),
          actions: <Widget>[
            TextButton(
              child: Text(
                'Cancel',
                style: TextStyle(fontSize: 18, color: Colors.red),
              ),
              onPressed: () {
                Navigator.of(context).pop();
                deleteSnackTicket(selectedSnackTicketId!);
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> showConfirmMovieSelectionDialog(
      BuildContext context, Map<String, dynamic> movie) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false, // User must tap a button
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: Text('Confirm Movie',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (movie['showPhoto'] != null)
                Image.network(movie['showPhoto'],
                    width: 100, height: 150, fit: BoxFit.cover),
              Text(movie['showName'] ?? 'Unknown',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            ],
          ),
          actions: <Widget>[
            TextButton(
              child: Text(
                'Cancel',
                style: TextStyle(fontSize: 18, color: Colors.red),
              ),
              onPressed: () {
                Navigator.of(context).pop();
                selectedTicketId = null;
                deleteSnackTicket(selectedSnackTicketId!);
              },
            ),
            TextButton(
              child: Text(
                'Confirm',
                style: TextStyle(fontSize: 18, color: Colors.blue),
              ),
              onPressed: () {
                Navigator.of(context).pop();
                confirmBooking();
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> showConfirmationDialog(BuildContext context,
      double discountedTotal, List<SnackModel> items, VoidCallback onConfirm) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false, // User must tap a button
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: Row(
            children: [
              Icon(Icons.shopping_cart, color: Colors.blue, size: 30),
              SizedBox(width: 10),
              Text(
                'Confirm Order',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                Text(
                  'You are about to order the following items:',
                  style: TextStyle(fontSize: 18),
                ),
                SizedBox(height: 10),
                ...items.map((item) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${item.name}',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      ...item.sizesQuantities.entries
                          .where((entry) => entry.value > 0)
                          .map((entry) {
                        return Padding(
                          padding: const EdgeInsets.only(left: 10, top: 5),
                          child: Text(
                            'Size ${entry.key}: ${entry.value}',
                            style: TextStyle(fontSize: 14),
                          ),
                        );
                      }).toList(),
                      SizedBox(height: 10),
                    ],
                  );
                }).toList(),
                Divider(height: 20, thickness: 2),
                Text(
                  'Total Price after discount: \₪ ${discountedTotal.toStringAsFixed(2)}',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 10),
                Text(
                  'The amount will be deducted from your account.',
                  style: TextStyle(fontSize: 16),
                ),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: Text(
                'Cancel',
                style: TextStyle(fontSize: 18, color: Colors.red),
              ),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: Text(
                'Confirm',
                style: TextStyle(fontSize: 18, color: Colors.blue),
              ),
              onPressed: () {
                Navigator.of(context).pop();
                onConfirm(); // Call the provided callback to place the order
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> placeOrder() async {
    final cart = Provider.of<Cart>(context, listen: false);
    final items = cart.getItems(widget.userId);
    double total = items.fold(0, (sum, item) => sum + item.price);
    double discountedTotal = total * 0.9;

    await showConfirmationDialog(context, discountedTotal, items, () async {
      List<Map<String, dynamic>> sizeQuantities = items.map((item) {
        return {
          'snack_id': item.snack_id,
          'sizes': item.sizesQuantities.entries
              .where((e) => e.value > 0)
              .map((e) => {
                    'size': e.key,
                    'quantity': e.value,
                  })
              .toList(),
        };
      }).toList();

      var url = Uri.parse('${widget.baseUrl}/Sticket/${widget.userId}');
      var response = await http.post(url,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'sizeQuantities': sizeQuantities}));

      if (response.statusCode == 201) {
        final snackTicket = jsonDecode(response.body);
        selectedSnackTicketId = snackTicket['_id'];
        print('Snack ticket created successfully');
        await showMovieSelectionDialog(context);
      } else {
        print('Failed to place snack order: ${response.body}');
      }
    });
  }

  Future<void> confirmBooking() async {
    print('Confirming booking with:');
    print('Ticket ID: $selectedTicketId');
    print('Snack Ticket ID: $selectedSnackTicketId');
    print('User ID: ${widget.userId}');

    if (selectedTicketId == null || selectedSnackTicketId == null) {
      print('Error: One or both IDs are null');
      return;
    }

    var url = Uri.parse('${widget.baseUrl}/book');
    var response = await http.post(url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'ticket_id': selectedTicketId,
          'snackticket_id': selectedSnackTicketId,
          'user': widget.userId,
        }));

    if (response.statusCode == 200) {
      print('Order placed successfully');
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(
            'Booking added successfully. You can cancel it within 2 days.'),
      ));
      final cart = Provider.of<Cart>(context, listen: false);
      cart.clearCart(widget.userId);
    } else {
      print('Failed to place order: ${response.body}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<Cart>(context);
    final items = cart.getItems(widget.userId);

    double total = items.fold(0, (sum, item) => sum + item.price);

    return Scaffold(
      appBar: AppBar(
        title: Text('Shopping Cart'),
        centerTitle: true,
        leading: Container(),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                return CartItem(
                  item: item,
                  onRemove: () => cart.removeItem(widget.userId, item),
                );
              },
            ),
          ),
          PriceDetails(total: total),
          PlaceOrderButton(onPlaceOrder: placeOrder),
        ],
      ),
    );
  }
}

class PriceDetails extends StatelessWidget {
  final double total;

  PriceDetails({required this.total});

  @override
  Widget build(BuildContext context) {
    double discountedTotal = total * 0.9;
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.5),
            spreadRadius: 2,
            blurRadius: 5,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('Total Price',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          Row(
            children: [
              Text(
                '\₪ ${total.toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  decoration: TextDecoration.lineThrough,
                  decorationColor: Colors.red,
                  decorationThickness: 1.5,
                  color: Colors.black,
                ),
              ),
              SizedBox(width: 10),
              Text(
                '\₪ ${discountedTotal.toStringAsFixed(2)}',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class PlaceOrderButton extends StatelessWidget {
  final VoidCallback onPlaceOrder;

  PlaceOrderButton({required this.onPlaceOrder});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20),
      child: ElevatedButton(
        onPressed: onPlaceOrder,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue,
          padding: EdgeInsets.symmetric(vertical: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
        child: Text('Place Order',
            style: TextStyle(fontSize: 20, color: Colors.white)),
      ),
    );
  }
}
