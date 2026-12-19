
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DealerCartScreen extends StatefulWidget {
  final Map<String, dynamic>? product;

  const DealerCartScreen({super.key, this.product});

  static final List<Map<String, dynamic>> cartItems = [];

  static void addProduct(Map<String, dynamic> product) {
    final index = cartItems.indexWhere(
      (item) => item['productId'] == product['productId'],
    );

    if (index != -1) {
      cartItems[index]['quantity']++;
    } else {
      cartItems.add({...product, 'quantity': 1});
    }
  }

  @override
  State<DealerCartScreen> createState() => _DealerCartScreenState();
}

class _DealerCartScreenState extends State<DealerCartScreen> {
  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();

  bool isPlacingOrder = false;

  @override
  void initState() {
    super.initState();

    if (widget.product != null) {
      DealerCartScreen.addProduct(widget.product!);
    }

    loadDealerDetails();
  }

  Future<void> loadDealerDetails() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final doc = await FirebaseFirestore.instance
        .collection('dealers')
        .doc(user.uid)
        .get();

    if (!mounted || !doc.exists) return;

    final data = doc.data()!;

    nameController.text = data['name'] ?? '';
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    super.dispose();
  }

  double get totalPrice {
    double total = 0;

    for (final item in DealerCartScreen.cartItems) {
      total += (item['price'] as num) *
          (item['quantity'] as int);
    }

    return total;
  }

  void increaseQuantity(int index) {
    setState(() {
      DealerCartScreen.cartItems[index]['quantity']++;
    });
  }

  void decreaseQuantity(int index) {
    setState(() {
      final item = DealerCartScreen.cartItems[index];

      if (item['quantity'] > 1) {
        item['quantity']--;
      }
    });
  }

  void removeItem(int index) {
    setState(() {
      DealerCartScreen.cartItems.removeAt(index);
    });
  }

  Future<void> placeBulkOrder() async {
    if (!_formKey.currentState!.validate()) return;

    if (DealerCartScreen.cartItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Your cart is empty')),
      );
      return;
    }

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please login again')),
      );
      return;
    }

    setState(() => isPlacingOrder = true);

    try {
      final dealerDoc = await FirebaseFirestore.instance
          .collection('dealers')
          .doc(user.uid)
          .get();

      if (!dealerDoc.exists ||
          dealerDoc.data()?['status'] != 'Approved') {
        throw Exception('Your dealer account is not approved.');
      }

      final orderItems = DealerCartScreen.cartItems.map((item) {
        return {
          'productName': item['name'],
          'productId': item['productId'],
          'price': item['price'],
          'quantity': item['quantity'],
          'imageUrl': item['imageUrl'] ?? '',
        };
      }).toList();

      final order = await FirebaseFirestore.instance
          .collection('orders')
          .add({
        'userId': user.uid,
        'dealerId': user.uid,
        'dealerName': nameController.text.trim(),
        'dealerEmail': user.email ?? '',
        'customerName': nameController.text.trim(),
        'phone': phoneController.text.trim(),
        'address': addressController.text.trim(),
        'items': orderItems,
        'totalAmount': totalPrice,
        'orderType': 'Dealer',
        'orderStatus': 'Placed',
        'paymentStatus': 'Pending',
        'createdAt': FieldValue.serverTimestamp(),
      });

      DealerCartScreen.cartItems.clear();

      if (!mounted) return;

      setState(() => isPlacingOrder = false);

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Bulk Order Placed!'),
          content: Text(
            'Your dealer order has been submitted.\n\n'
            'Order ID:\n${order.id}',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                Navigator.pop(context);
              },
              child: const Text('OK'),
            ),
          ],
        ),
      );
    } catch (error) {
      if (!mounted) return;

      setState(() => isPlacingOrder = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to place order: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = DealerCartScreen.cartItems;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dealer Bulk Cart'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: items.isEmpty
          ? const Center(child: Text('Your dealer cart is empty'))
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
                            width: 60,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) =>
                                const Icon(Icons.water_drop),
                          ),
                          title: Text(item['name'] ?? 'Product'),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Dealer price: ₹${item['price']}'),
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
                            icon: const Icon(Icons.delete, color: Colors.red),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'Wholesale Total: ₹${totalPrice.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          TextFormField(
                            controller: nameController,
                            decoration: const InputDecoration(
                              labelText: 'Dealer Name',
                              border: OutlineInputBorder(),
                            ),
                            validator: (value) =>
                                value == null || value.trim().isEmpty
                                    ? 'Enter dealer name'
                                    : null,
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: phoneController,
                            keyboardType: TextInputType.phone,
                            decoration: const InputDecoration(
                              labelText: 'Phone Number',
                              border: OutlineInputBorder(),
                            ),
                            validator: (value) =>
                                value == null ||
                                        !RegExp(r'^[0-9]{10}$')
                                            .hasMatch(value.trim())
                                    ? 'Enter a valid 10-digit number'
                                    : null,
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: addressController,
                            maxLines: 2,
                            decoration: const InputDecoration(
                              labelText: 'Delivery Address',
                              border: OutlineInputBorder(),
                            ),
                            validator: (value) =>
                                value == null || value.trim().isEmpty
                                    ? 'Enter delivery address'
                                    : null,
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton(
                              onPressed: isPlacingOrder
                                  ? null
                                  : placeBulkOrder,
                              child: isPlacingOrder
                                  ? const CircularProgressIndicator()
                                  : const Text('Place Bulk Order'),
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
