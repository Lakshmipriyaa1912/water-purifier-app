
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminServiceBookingsScreen extends StatelessWidget {
  const AdminServiceBookingsScreen({super.key});

  Future<void> updateStatus(
    String bookingId,
    String status,
  ) async {
    await FirebaseFirestore.instance
        .collection('service_bookings')
        .doc(bookingId)
        .update({
      'status': status,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Service Bookings'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),

      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('service_bookings')
            .orderBy('createdAt', descending: true)
            .snapshots(),

        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text('Error: ${snapshot.error}'),
            );
          }

          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (!snapshot.hasData ||
              snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text('No service bookings found'),
            );
          }

          final bookings = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: bookings.length,

            itemBuilder: (context, index) {
              final doc = bookings[index];
              final booking = doc.data();

              final name =
                  booking['customerName'] ?? 'Customer';

              final phone =
                  booking['phone'] ?? '';

              final product =
                  booking['productName'] ?? 'Product';

              final service =
                  booking['serviceType'] ?? 'Service';

              final address =
                  booking['address'] ?? '';

              final status =
                  booking['status'] ?? 'Pending';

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
                margin: const EdgeInsets.only(bottom: 15),

                child: Padding(
                  padding: const EdgeInsets.all(16),

                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,

                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text('Phone: $phone'),
                      Text('Product: $product'),
                      Text('Service Type: $service'),
                      Text('Address: $address'),

                      const SizedBox(height: 12),

                      Row(
                        children: [
                          const Text(
                            'Status: ',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          Text(
                            status,
                            style: TextStyle(
                              color: statusColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      DropdownButtonFormField<String>(
                        value: [
                          'Pending',
                          'Accepted',
                          'Completed',
                          'Cancelled',
                        ].contains(status)
                            ? status
                            : 'Pending',

                        decoration: const InputDecoration(
                          labelText: 'Update Booking Status',
                          border: OutlineInputBorder(),
                        ),

                        items: const [
                          DropdownMenuItem(
                            value: 'Pending',
                            child: Text('Pending'),
                          ),
                          DropdownMenuItem(
                            value: 'Accepted',
                            child: Text('Accepted'),
                          ),
                          DropdownMenuItem(
                            value: 'Completed',
                            child: Text('Completed'),
                          ),
                          DropdownMenuItem(
                            value: 'Cancelled',
                            child: Text('Cancelled'),
                          ),
                        ],

                        onChanged: (newStatus) async {
                          if (newStatus == null) return;

                          try {
                            await updateStatus(
                              doc.id,
                              newStatus,
                            );

                            if (!context.mounted) return;

                            ScaffoldMessenger.of(context)
                                .showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Status updated to $newStatus',
                                ),
                              ),
                            );
                          } catch (e) {
                            if (!context.mounted) return;

                            ScaffoldMessenger.of(context)
                                .showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Update failed: $e',
                                ),
                              ),
                            );
                          }
                        },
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
