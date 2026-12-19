
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class MyServiceBookingsScreen extends StatelessWidget {
  const MyServiceBookingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(
          child: Text('Please login first'),
        ),
      );
    }

    debugPrint('Logged-in UID: ${user.uid}');

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Service Bookings'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),

      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('service_bookings')
            .where('userId', isEqualTo: user.uid)
            .snapshots(),

        builder: (context, snapshot) {

          if (snapshot.hasError) {
            debugPrint('Firestore Error: ${snapshot.error}');

            return Center(
              child: Text(
                'Error: ${snapshot.error}',
              ),
            );
          }

          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (!snapshot.hasData) {
            return const Center(
              child: Text('No data received'),
            );
          }

          final bookings = snapshot.data!.docs;

          debugPrint('Bookings found: ${bookings.length}');

          if (bookings.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.event_busy,
                    size: 60,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 15),
                  const Text(
                    'No service bookings found',
                    style: TextStyle(fontSize: 18),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'UID: ${user.uid}',
                    style: const TextStyle(fontSize: 11),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: bookings.length,

            itemBuilder: (context, index) {
              final booking = bookings[index].data();

              final productName =
                  booking['productName'] ?? 'Product';

              final serviceType =
                  booking['serviceType'] ?? 'Service';

              final status =
                  booking['status'] ?? 'Pending';

              final address =
                  booking['address'] ?? 'Address not available';

              Color statusColor = Colors.orange;

              if (status == 'Accepted') {
                statusColor = Colors.blue;
              } else if (status == 'Completed') {
                statusColor = Colors.green;
              } else if (status == 'Cancelled') {
                statusColor = Colors.red;
              }

              return Card(
                elevation: 3,
                margin: const EdgeInsets.only(bottom: 12),

                child: Padding(
                  padding: const EdgeInsets.all(16),

                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,

                    children: [
                      Text(
                        productName,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 10),

                      Text('Service Type: $serviceType'),

                      const SizedBox(height: 8),

                      Row(
                        children: [
                          const Text('Status: '),

                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 5,
                            ),

                            decoration: BoxDecoration(
                              color: statusColor.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(20),
                            ),

                            child: Text(
                              status,
                              style: TextStyle(
                                color: statusColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      Text('Address: $address'),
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
