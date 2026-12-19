import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'cart_screen.dart';
import 'my_orders_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  /// false = place the order directly (no payment)
  /// true  = open Razorpay (needs the Cloudflare Worker working)
  static const bool payOnline = false;

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController addressController = TextEditingController();

  static const String workerUrl =
      'https://water-purifier-payment.priyaasakthi12.workers.dev';

  late Razorpay razorpay;

  bool isPlacingOrder = false;
  String? currentOrderId;

  double get totalPrice {
    double total = 0;

    for (var item in CartScreen.cartItems) {
      total += (item['price'] as num) * (item['quantity'] as int);
    }

    return total;
  }

  @override
  void initState() {
    super.initState();

    razorpay = Razorpay();
    razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, handlePaymentSuccess);
    razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, handlePaymentError);
    razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, handleExternalWallet);
  }

  @override
  void dispose() {
    razorpay.clear();
    nameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    super.dispose();
  }

  Future<Map<String, dynamic>> callWorker(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('Please login again');
    }

    final idToken = await user.getIdToken();

    final response = await http.post(
      Uri.parse('$workerUrl/$endpoint'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $idToken',
      },
      body: jsonEncode(body),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode != 200) {
      throw Exception(data['error'] ?? 'Payment server error');
    }

    return Map<String, dynamic>.from(data);
  }

  /// Saves the order in Firestore and returns its reference.
  Future<DocumentReference> _createOrder({
    required User user,
    required String orderStatus,
  }) {
    final List<Map<String, dynamic>> orderItems =
        CartScreen.cartItems.map((item) {
      return {
        'productName': item['name'],
        'productSlug': item['slug'],
        'price': item['price'],
        'quantity': item['quantity'],
        'imageUrl': item['imageUrl'],
      };
    }).toList();

    return FirebaseFirestore.instance.collection('orders').add({
      'userId': user.uid,
      'customerName': nameController.text.trim(),
      'phone': phoneController.text.trim(),
      'address': addressController.text.trim(),
      'items': orderItems,
      'totalAmount': totalPrice,
      'orderStatus': orderStatus,
      'paymentStatus': 'Pending',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  void _showSuccessDialog(String title, String message, String orderId) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(title),
          content: Text('$message\n\nOrder ID:\n$orderId'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
              child: const Text('OK'),
            ),
            TextButton(
              onPressed: () {
                final navigator = Navigator.of(context);
                Navigator.of(dialogContext).pop();
                navigator.popUntil((route) => route.isFirst);
                navigator.push(
                  MaterialPageRoute(
                    builder: (_) => const MyOrdersScreen(),
                  ),
                );
              },
              child: const Text('View My Orders'),
            ),
          ],
        );
      },
    );
  }

  Future<void> placeOrder() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (CartScreen.cartItems.isEmpty) {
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

    setState(() {
      isPlacingOrder = true;
    });

    try {
      // ---------- MODE 1: place order without payment ----------
      if (!CheckoutScreen.payOnline) {
        final order = await _createOrder(user: user, orderStatus: 'Placed');

        CartScreen.cartItems.clear();

        if (!mounted) return;

        setState(() {
          isPlacingOrder = false;
        });

        _showSuccessDialog(
          'Order Placed!',
          'Thank you. Your order has been placed.',
          order.id,
        );
        return;
      }

      // ---------- MODE 2: Razorpay payment ----------
      final order = await _createOrder(
        user: user,
        orderStatus: 'Awaiting Payment',
      );

      currentOrderId = order.id;

      final razorpayData = await callWorker(
        'create-order',
        {'firestoreOrderId': order.id},
      );

      if (!mounted) return;

      final options = {
        'key': razorpayData['keyId'],
        'amount': razorpayData['amount'],
        'currency': razorpayData['currency'],
        'order_id': razorpayData['razorpayOrderId'],
        'name': 'Water Purifier Store',
        'description': 'Water Purifier Order Payment',
        'prefill': {
          'contact': phoneController.text.trim(),
          'email': user.email ?? '',
        },
        'theme': {'color': '#2196F3'},
      };

      setState(() {
        isPlacingOrder = false;
      });

      razorpay.open(options);
    } catch (error) {
      if (!mounted) return;

      setState(() {
        isPlacingOrder = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to place order: $error')),
      );
    }
  }

  Future<void> handlePaymentSuccess(PaymentSuccessResponse response) async {
    if (currentOrderId == null ||
        response.paymentId == null ||
        response.signature == null) {
      return;
    }

    setState(() {
      isPlacingOrder = true;
    });

    try {
      await callWorker(
        'verify-payment',
        {
          'firestoreOrderId': currentOrderId,
          'paymentId': response.paymentId,
          'signature': response.signature,
        },
      );

      CartScreen.cartItems.clear();

      if (!mounted) return;

      setState(() {
        isPlacingOrder = false;
      });

      final orderId = currentOrderId!;
      currentOrderId = null;

      _showSuccessDialog(
        'Payment Successful!',
        'Your payment has been verified.',
        orderId,
      );
    } catch (error) {
      if (!mounted) return;

      setState(() {
        isPlacingOrder = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Payment was received, but verification failed. '
            'Please contact support. Your cart has been kept.',
          ),
          duration: Duration(seconds: 6),
        ),
      );

      debugPrint('Payment verification error: $error');
    }
  }

  void handlePaymentError(PaymentFailureResponse response) {
    if (!mounted) return;

    setState(() {
      isPlacingOrder = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Payment failed or cancelled: ${response.message ?? 'Please try again'}',
        ),
      ),
    );
  }

  void handleExternalWallet(ExternalWalletResponse response) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('External wallet selected: ${response.walletName ?? ''}'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Customer Details',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter your name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone Number',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter your phone number';
                  }
                  if (!RegExp(r'^[0-9]{10}$').hasMatch(value.trim())) {
                    return 'Enter a valid 10-digit phone number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: addressController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Delivery Address',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter your delivery address';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              const Text(
                'Order Summary',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              ...CartScreen.cartItems.map((item) {
                final itemTotal =
                    (item['price'] as num) * (item['quantity'] as int);

                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(item['name'].toString()),
                  subtitle: Text('Quantity: ${item['quantity']}'),
                  trailing: Text('₹${itemTotal.toStringAsFixed(2)}'),
                );
              }),
              const Divider(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total Amount',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    '₹${totalPrice.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isPlacingOrder ? null : placeOrder,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: isPlacingOrder
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                          CheckoutScreen.payOnline ? 'Pay Now' : 'Place Order',
                          style: const TextStyle(fontSize: 16),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}