
import 'package:flutter/material.dart';
import 'checkout_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  static final List<Map<String, dynamic>> cartItems = [];

  static void addProduct(Map<String, dynamic> product) {
    final index = cartItems.indexWhere(
      (item) => item['slug'] == product['slug'],
    );

    if (index != -1) {
      cartItems[index]['quantity']++;
    } else {
      cartItems.add({
        ...product,
        'quantity': 1,
      });
    }
  }

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  double get totalPrice {
    double total = 0;

    for (var item in CartScreen.cartItems) {
      total += (item['price'] as num) *
          (item['quantity'] as int);
    }

    return total;
  }

  void increaseQuantity(int index) {
    setState(() {
      CartScreen.cartItems[index]['quantity']++;
    });
  }

  void decreaseQuantity(int index) {
    setState(() {
      if (CartScreen.cartItems[index]['quantity'] > 1) {
        CartScreen.cartItems[index]['quantity']--;
      }
    });
  }

  void removeItem(int index) {
    setState(() {
      CartScreen.cartItems.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    final items = CartScreen.cartItems;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Cart'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: items.isEmpty
          ? const Center(
              child: Text(
                'Your cart is empty',
                style: TextStyle(fontSize: 18),
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final item = items[index];

                      return Card(
                        margin: const EdgeInsets.all(10),
                        child: ListTile(
                          leading: Image.network(
                            item['imageUrl'] ?? '',
                            width: 65,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stack) {
                              return const Icon(Icons.broken_image);
                            },
                          ),
                          title: Text(item['name'] ?? 'Product'),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('₹${item['price']}'),
                              Row(
                                children: [
                                  IconButton(
                                    onPressed: () =>
                                        decreaseQuantity(index),
                                    icon: const Icon(Icons.remove_circle_outline),
                                  ),
                                  Text('${item['quantity']}'),
                                  IconButton(
                                    onPressed: () =>
                                        increaseQuantity(index),
                                    icon: const Icon(Icons.add_circle_outline),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          trailing: IconButton(
                            onPressed: () => removeItem(index),
                            icon: const Icon(
                              Icons.delete,
                              color: Colors.red,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text(
                        'Total: ₹${totalPrice.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const CheckoutScreen(),
                              ),
                            );
                          },
                          child: const Text('Proceed to Checkout'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
