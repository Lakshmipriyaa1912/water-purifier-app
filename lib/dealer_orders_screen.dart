
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DealerOrdersScreen extends StatelessWidget {
  const DealerOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Please login again')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Bulk Orders'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('orders')
            .where('dealerId', isEqualTo: user.uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text('Unable to load dealer orders'),
            );
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                'No bulk orders yet',
                style: TextStyle(fontSize: 18),
              ),
            );
          }

          final orders = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index].data()
                  as Map<String, dynamic>;

              final items = order['items'] as List<dynamic>? ?? [];

              return Card(
                elevation: 3,
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Order ID: ${orders[index].id}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text('Dealer: ${order['dealerName'] ?? ''}'),
                      Text('Phone: ${order['phone'] ?? ''}'),
                      Text('Address: ${order['address'] ?? ''}'),
                      const Divider(),
                      const Text(
                        'Products',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      ...items.map((item) {
                        final data =
                            item as Map<String, dynamic>;

                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            data['productName'] ?? 'Product',
                          ),
                          subtitle: Text(
                            'Quantity: ${data['quantity']}',
                          ),
                          trailing: Text(
                            '₹${((data['price'] as num) * (data['quantity'] as num)).toStringAsFixed(2)}',
                          ),
                        );
                      }),
                      const Divider(),
                      Text(
                        'Total: ₹${order['totalAmount'] ?? 0}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Status: ${order['orderStatus'] ?? 'Pending'}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
